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

DeclareGlobalFunction(QGNAG_IndexVarChars, function( rec_info )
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
