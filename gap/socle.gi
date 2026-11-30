#############################################################################
##
#W  socle.gi                       QGNAG                     
##
## Defines the Verma module Vpλq and computes the socle S(λ) \subsec
## V(λ). It also calculates dim Spλq, determines the characters char S(λ) and
## defines the top-to-bottom permutation p : Λ \to Λ. It also computes its
## Hilbert series H̃pλq and checks whether it is palindromic.
##
#############################################################################

InstallGlobalFunction( QGNAG_Character, function( L, Simple, BasisNichols, NicholsGradingData)
    local all_data_deg,
          s_j,
          coeffs,
          idx_bi,
          bi,
          deg,
          DimNichols,
          BasisMod,
          S,
          BasisSubMod,
          HScoeffs,
          verma_data,
          counts,
          graded_vectors,
          i;

    DimNichols := Length(BasisNichols);
    BasisMod   := Basis(L);
    
    # Construcción del submódulo S
    S           := SubAlgebraModule( L, List([1..Length(Simple.base)], i -> BasisMod[DimNichols * i]) );
    BasisSubMod := Basis( S );

    # Inicializamos los registros para contar y para almacenar los vectores por grado
    counts         := rec();
    graded_vectors := rec();
    
    for i in NicholsGradingData do
        counts.(String(i.graded_i))         := 0;
        graded_vectors.(String(i.graded_i)) := [];
    od;

    # Bucle principal
    for s_j in BasisSubMod do
        coeffs := Coefficients(BasisMod, s_j);
        
        # Encontrar el primer índice no nulo de manera eficiente
        idx_bi := First([1..Length(coeffs)], i -> coeffs[i] <> 0);
        
        if idx_bi <> fail then
            idx_bi := RemInt(idx_bi, DimNichols);
            if idx_bi = 0 then
                idx_bi := DimNichols;
            fi;

            # Extraer el grado algebraico
            bi  := BasisNichols[idx_bi];
            deg := Length(bi[1][1]);

            # Si el grado pertenece a la graduación conocida, clasificamos el vector
            if IsBound(counts.(String(deg))) then
                counts.(String(deg)) := counts.(String(deg)) + 1;
                Add(graded_vectors.(String(deg)), s_j);
            fi;
        fi;
    od;

    # Reconstruir HScoeffs a partir de los contadores precalculados
    HScoeffs := List(NicholsGradingData, i -> 
        rec( graded_i := i.graded_i, count := counts.(String(i.graded_i)) )
    );

    # Empaquetamos todo en verma_data con la nueva clave GradedBasis
    verma_data := rec(
        HScoeffs    := HScoeffs,
        VermaModule := L, 
        Socle       := S,
        GradedBasis := graded_vectors,
        n_gens_simple_DG := ( Length(GeneratorsOfGroup(Source(Simple.simple))) + Order( Source(Simple.simple) ) ), 
    );

    return verma_data;
end);


#############################################################################
##  Hilbert series
#############################################################################

InstallGlobalFunction(QGNAG_PermutationFromRecInfo, function( data_rec_info )
    local i,
          rec_info,
          degrees,
          top_degree,
          bottom_degree,
          top_modules,
          bottom_modules,
          top_module,
          bottom_module,
          perm_list;

    perm_list := [1..Length(data_rec_info)];
    for i in [1..Length(data_rec_info)] do
        rec_info      := data_rec_info[i];
        degrees       := List(RecNames(rec_info), Int);
        top_degree    := Maximum(degrees);
        bottom_degree := Minimum(degrees);
        top_modules   := rec_info.(String(top_degree)); # Unique module in the top degree.
        if Length(top_modules) <> 1 then
            Error("Top degree of data_rec_info[", i, "] does not contain a unique module");
        fi;
        top_module     := top_modules[1][2];
        bottom_modules := rec_info.(String(bottom_degree)); # Module in the bottom degree.
        if Length(bottom_modules) <> 1 then
            Error("Bottom degree of data_rec_info[", i, "] does not contain a unique module");
        fi;
        bottom_module := bottom_modules[1][2];
        perm_list[top_module] := bottom_module;
    od;
    return PermList(perm_list);
end);



#############################################################################
##  Hilbert series
#############################################################################

InstallGlobalFunction( QGNAG_HSPalindromic, function( data_record_data_decomp, degreeofreps )
    local series, not_palindromic, i;

    series          := QGNAG_HilbertSeriesCoefficients( data_record_data_decomp, degreeofreps );
    not_palindromic := Filtered( [ 1 .. Length( series ) ], i -> not QGNAG_IsPal( series[i] ) );

    if IsEmpty( not_palindromic ) then
        Print( "All the ", Length( series ), " Hilbert series are palindromic.\n" );
        return true;
    fi;

    Print( "false\n" );
    for i in not_palindromic do
        Print( "The Hilbert series of L(lambda_", i, ") is not palindromic.\n" );
        Print( "    [ dimension, degree ] = ", series[i], "\n" );
    od;
    return not_palindromic;
end );

#############################################################################
##  Palyndoromic
#############################################################################

InstallGlobalFunction(QGNAG_IsPal, function( L )
    local m, k;

    m := Length(L);

    for k in [1 .. QuoInt(m, 2)] do
        if L[k][1] <> L[m - k + 1][1] then
            return false;
        fi;
    od;

    return true;
end);;

InstallGlobalFunction(QGNAG_IndexVarChars, function( rec_info )
    local degrees, 
          max_degree, 
          pair;
    degrees    := List(RecNames(rec_info), Int);
    max_degree := Maximum(degrees);
    pair       := rec_info.(max_degree);
    return pair[1][2];
end);;


# ==============================================================================
# Top-degree tensor permutation
# ==============================================================================

InstallGlobalFunction( QGNAG_TopDegreeTensorPermutation, function(data_record_data_decomp)
    local bijs_by_degree,
          data_rec_info_neg,
          check,
          IndexTopDegreeModule,
          index_top_degree_modules, 
          tau;

    bijs_by_degree    := List( data_record_data_decomp, QGNAG_DecompositionFromNegativeDegreeToZero );
    data_rec_info_neg := List( bijs_by_degree, QGNAG_MultiplicitiesToDecomposition );
    check             := ForAll( data_rec_info_neg, r -> Maximum(List(RecNames(r), Int)) = 0 );
        
    if not check then
        Error("Invalid degree: maximum degree is not 0");
    fi;
        
    IndexTopDegreeModule := function(rec_info)
        local degrees,
              n_top,
              pair;
        degrees := List(RecNames(rec_info), Int);
        n_top   := Maximum(degrees);
        pair    := rec_info.(n_top);
        return pair[1][2];
    end;
        
    index_top_degree_modules := List( data_rec_info_neg, IndexTopDegreeModule );
    tau                      := PermList(index_top_degree_modules);
        
    return tau;
end);



InstallGlobalFunction(QGNAG_HilbertSectionToLaTeX, function( filename, data_record_data_decomp, names, SimplesMn )
    local nW, 
          series, 
          dims, 
          n_top, 
          Lambda_L, 
          Lambda_V, 
          rest, 
          palindromic, 
          notpal,
          FamilyOf, 
          SeriesToString, 
          SetToString, 
          RomanOf, 
          out, 
          Emit,
          familydata, 
          f, 
          fam, 
          sym, 
          style, 
          with_subset, 
          all_in_fam, 
          members, 
          groups,
          pos, 
          i, 
          k, 
          g, 
          lambdaset, 
          excluded, 
          chunks,
          pals,
          degreeofreps,
          data_rec_info,
          tau,
          result;

          
    degreeofreps  := List( SimplesMn, s -> DegreeOfRepresentation( s.simple ) );;
    tau           := QGNAG_PermutationVarChars(data_record_data_decomp);;
    data_rec_info := Permuted( List( data_record_data_decomp, QGNAG_PrepareDecomposition ), tau );;
    pals          := QGNAG_HilbertSeriesIsPalindromic( data_record_data_decomp, degreeofreps );;

    familydata := ValueOption( "families" );
    if familydata = fail then
        familydata := [ [ "tau", "\\tau", "A", true ], [ "rho", "\\rho", "A", false ],
                        [ "chi", "\\chi", "A", false ], [ "eta", "\\eta", "B", false ] ];
    fi;

    nW := Length( data_rec_info );
    if Length( names ) <> nW or Length( degreeofreps ) <> nW or Length( pals ) <> nW then
        Error( "data_rec_info, names, degreeofreps and pals must have the same length" );
    fi;

    # series[i] = [ [degree, total], ... ] sorted by degree; total = dimension of the graded piece
    series := List( data_rec_info, function( rec_info )
        local degrees, d, res;
        degrees := List( RecNames( rec_info ), Int );
        Sort( degrees );
        res := [];
        for d in degrees do
            Add( res, [ d, Sum( rec_info.(String(d)), p -> p[1] * degreeofreps[ p[2] ] ) ] );
        od;
        return res;
    end );
    dims   := List( series, s -> Sum( s, p -> p[2] ) );
    n_top  := Maximum( List( series, Length ) );
    Lambda_L := Filtered( [1 .. nW], i -> Length( series[i] ) = 1 );
    Lambda_V := Filtered( [1 .. nW], i -> Length( series[i] ) = n_top );
    rest     := Difference( [1 .. nW], Union( Lambda_L, Lambda_V ) );

    notpal      := Filtered( [1 .. nW], i -> pals[i] <> true );
    palindromic := IsEmpty( notpal );
    if not palindromic then
        Print( "[WARNING] H(lambda) is not palindromic for the weights ", notpal, "\n" );
    fi;

    FamilyOf := function( name )
        local fd, m;
        for fd in familydata do
            m := fd[ Length( fd ) ];
            if Length( fd ) = 4 then m := fd[2]; fi;
            if PositionSublist( name, m ) <> fail then return fd[1]; fi;
        od;
        Error( "unknown family in the name ", name, "; the families are ", List( familydata, fd -> fd[1] ) );
    end;

    SeriesToString := function( s )
        local terms, p, term;
        terms := [];
        for p in s do
            if p[2] = 0 then continue; fi;
            if p[1] = 0 then
                term := String( p[2] );
            elif p[2] = 1 then
                term := Concatenation( "t^{", String( p[1] ), "}" );
            else
                term := Concatenation( String( p[2] ), "t^{", String( p[1] ), "}" );
            fi;
            Add( terms, term );
        od;
        return JoinStringsWithSeparator( terms, " + " );
    end;

    SetToString := function( positions )
        return Concatenation( "\\{", JoinStringsWithSeparator( List( positions, i -> names[i] ), ", " ), "\\}" );
    end;

    RomanOf := function( k )
        local values, symbols, s, j;
        values  := [ 1000, 900, 500, 400, 100, 90, 50, 40, 10, 9, 5, 4, 1 ];
        symbols := [ "m", "cm", "d", "cd", "c", "xc", "l", "xl", "x", "ix", "v", "iv", "i" ];
        s := "";
        for j in [ 1 .. Length( values ) ] do
            while k >= values[j] do
                Append( s, symbols[j] );
                k := k - values[j];
            od;
        od;
        return s;
    end;

    out := OutputTextFile( filename, false );
    SetPrintFormattingStatus( out, false );
    Emit := function( str ) AppendTo( out, str ); end;

    # ------------------------------------------------------------------ introduction and lemma
    Emit( "\\subsection{Hilbert series}\\label{sec:hilbert}\n\n" );
    Emit( "We compute the Hilbert series and the dimension of every simple $\\D$-module. " );
    Emit( "This is done in \\com{socle.gi} as explained above.\n\n" );
    Emit( "Let us first extract the information about $\\Lambda_L\\cup\\Lambda_V$.\n" );
    Emit( "\\begin{lemma}\n\tThe following holds:\n\t\\begin{align*}\n" );
    Emit( Concatenation( "\t\t\\Lambda_L&= ", SetToString( Lambda_L ), ", \\\\\n" ) );
    chunks := [];
    for k in [ 0 .. QuoInt( Length( Lambda_V ) + 3, 4 ) - 1 ] do
        Add( chunks, Lambda_V{ [ 4*k + 1 .. Minimum( 4*k + 4, Length( Lambda_V ) ) ] } );
    od;
    Emit( "\t\t\\Lambda_V&=\\{" );
    for k in [ 1 .. Length( chunks ) ] do
        if k > 1 then Emit( "\t\t&\\qquad " ); fi;
        Emit( JoinStringsWithSeparator( List( chunks[k], i -> names[i] ), ", " ) );
        if k < Length( chunks ) then Emit( ", \\\\\n" ); fi;
    od;
    Emit( "\\}.\n\t\\end{align*}\n\\end{lemma}\n" );
    Emit( "\\begin{proof}\n\tComputed with \\texttt{socle.gi}.\n\\end{proof}\n" );

    # ------------------------------------------------------------------ proposition
    Emit( "\\begin{proposition}\\label{pro:verma-simple}\n\tThe following holds.\n\t\\begin{enumerate}[leftmargin=*]\n" );
    result := rec( L := Lambda_L, V := Lambda_V, groups := rec(), dims := dims, palindromic := palindromic, pals := pals );
    for f in familydata do
        fam := f[1];  sym := f[2];  style := f[3];  with_subset := f[4];
        all_in_fam := Filtered( [ 1 .. nW ], i -> FamilyOf( names[i] ) = fam );
        members    := Filtered( rest, i -> FamilyOf( names[i] ) = fam );
        if IsEmpty( members ) then continue; fi;
        excluded := Length( members ) < Length( all_in_fam );
        groups := [];
        for i in members do
            pos := PositionProperty( groups, g -> series[ g[1] ] = series[i] );
            if pos = fail then Add( groups, [ i ] ); else Add( groups[pos], i ); fi;
        od;
        result.groups.(fam) := groups;
        lambdaset := Concatenation( "\\Lambda_", sym, "'" );
        if not excluded then lambdaset := Concatenation( lambdaset, "=\\Lambda_", sym ); fi;
        if Length( groups ) = 1 then
            Emit( Concatenation( "\t\t\\item Assume $\\lambda\\in ", lambdaset, "=", SetToString( groups[1] ), "$. Then\n" ) );
            Emit( Concatenation( "\t\t\\[\n\t\t\\H(\\lambda)=", SeriesToString( series[ groups[1][1] ] ),
                                 ", \\quad \\dim \\L(\\lambda)=", String( dims[ groups[1][1] ] ), ".\n\t\t\\]\n" ) );
            continue;
        fi;
        if excluded then
            Emit( Concatenation( "\t\t\\item Assume $\\lambda\\in ", lambdaset, "$.\n" ) );
        else
            Emit( Concatenation( "\t\t\\item Assume $\\lambda\\in", lambdaset, "$. Then\n" ) );
        fi;
        Emit( "\t\t\\begin{itemize}[leftmargin=*]\n" );
        for k in [ 1 .. Length( groups ) ] do
            g := groups[k];
            if style = "A" then
                Emit( Concatenation( "\t\t\t\\item[(", RomanOf( k ), ")] If $\\lambda\\in", SetToString( g ) ) );
                if with_subset then Emit( Concatenation( "   \\subset\\Lambda_", sym, "'" ) ); fi;
                Emit( "$, then\n" );
                Emit( Concatenation( "\t\t\t\\[\n\t\t\t\\H(\\lambda)=", SeriesToString( series[ g[1] ] ),
                                     ", \\quad \\dim \\L(\\lambda)=", String( dims[ g[1] ] ), ".\n\t\t\t\\]\n" ) );
            else
                Emit( Concatenation( "\t\t\t\\item[(", RomanOf( k ), ")] If $\\lambda\\in ", SetToString( g ),
                                     "$, then $\\dim \\L(\\lambda)=", String( dims[ g[1] ] ), "$,\n" ) );
                Emit( Concatenation( "\t\t\t\\begin{align*}\n\t\t\t\t\\H(\\lambda)&=", SeriesToString( series[ g[1] ] ),
                                     ".\n\t\t\t\\end{align*}\n" ) );
            fi;
        od;
        Emit( "\t\t\\end{itemize}\n" );
    od;
    Emit( "\t\\end{enumerate}\n" );
    if palindromic then
        Emit( "\tIn particular, $\\H(\\lambda)$ is palindromic for every $\\lambda\\in \\Lambda$.\n" );
    fi;
    Emit( "\\end{proposition}\n\\begin{proof}\n\tComputed with \\texttt{socle.gi}.\n\\end{proof}\n" );
    CloseStream( out );

    Print( "Written ", filename, ": |Lambda_L| = ", Length( Lambda_L ), ", |Lambda_V| = ", Length( Lambda_V ),
           ", groups: ", List( RecNames( result.groups ), r -> [ r, Length( result.groups.(r) ) ] ),
           ", palindromic: ", palindromic, "\n" );
    return result;
end);;

### Hilbert


InstallGlobalFunction( QGNAG_WriteCharAndHilbertTeX, function( filename, data_record_data_decomp, names, simples, filtered, underline )
        local theta, n_top, excluded, written, out, i, rec_info, LName, degrees, d, pair, mult, idx,
          term, first_char, first, total, dim_total, degreeofreps, data_rec_info,
          data_rec_info_to_zero_negative, tau;

    data_rec_info_to_zero_negative := List( data_record_data_decomp, QGNAG_PrepareDecomposition );;
    tau           := QGNAG_PermutationVarChars(data_record_data_decomp);;
    data_rec_info := Permuted( data_rec_info_to_zero_negative, tau );;
    theta         := Length( data_rec_info );;
    n_top         := Maximum( List( data_rec_info, r -> Length( RecNames( r ) ) ) );
    
    degreeofreps  := List( simples, s -> DegreeOfRepresentation( s.simple ) );;
    #theta    := Length( data_rec_info );
    #n_top    := Maximum( List( data_rec_info, r -> Length( RecNames( r ) ) ) );
    excluded := [];
    if filtered then
        excluded := Filtered( [ 1 .. theta ], i -> Length( RecNames( data_rec_info[i] ) ) in [ 1, n_top ] );
    fi;
    written := [];

    out := OutputTextFile( filename, false );
    SetPrintFormattingStatus( out, false );
    for i in [ 1 .. theta ] do
        if i in excluded then
            continue;
        fi;
        Add( written, i );
        rec_info := data_rec_info[i];
        LName    := QGNAG_ExtractTuple( names[i] );
        degrees  := List( RecNames( rec_info ), Int );
        Sort( degrees );

        # character
        AppendTo( out, "\\subsubsection{$L", LName, "$}\n" );
        AppendTo( out, "\\[\n" );
        AppendTo( out, "\\operatorname{Char}", LName, " = " );
        first_char := true;
        for d in degrees do
            for pair in rec_info.(String(d)) do
                mult := pair[1];
                idx  := pair[2];
                if underline then
                    if mult = 1 then
                        term := StringFormatted( "\\underline{{{}}}[{}]", idx, d );
                    else
                        term := StringFormatted( "{}\\,\\underline{{{}}}[{}]", mult, idx, d );
                    fi;
                else
                    if mult = 1 then
                        term := StringFormatted( "{}[{}]", names[idx], d );
                    else
                        term := StringFormatted( "{}\\,{}[{}]", mult, names[idx], d );
                    fi;
                fi;
                if first_char then
                    AppendTo( out, term );
                    first_char := false;
                else
                    AppendTo( out, " + ", term );
                fi;
            od;
        od;
        AppendTo( out, "\n\\]\n\n" );

        # Hilbert series and dimension
        AppendTo( out, "\\[\n" );
        AppendTo( out, "\\operatorname{H}_{", LName, "}(t) = " );
        first     := true;
        dim_total := 0;
        for d in degrees do
            total := 0;
            for pair in rec_info.(String(d)) do
                total := total + pair[1] * degreeofreps[ pair[2] ];
            od;
            dim_total := dim_total + total;
            if d = 0 then
                term := StringFormatted( "{}", total );
            elif total = 1 then
                term := StringFormatted( "t^{{{}}}", d );
            else
                term := StringFormatted( "{}t^{{{}}}", total, d );
            fi;
            if first then
                AppendTo( out, term );
                first := false;
            else
                AppendTo( out, " + ", term );
            fi;
        od;
        AppendTo( out, "\n\\]\n" );
        AppendTo( out, "\\[\n\\dim L", LName, " = ", String( dim_total ), "\n\\]\n\n" );
    od;
    CloseStream( out );
    Print( "Written ", filename, ": ", Length( written ), " weights", ", excluded: ", excluded, "\n" );
    return rec( written := written, excluded := excluded );
end);;

