InstallGlobalFunction( QGNAG_ClassifySimplesIntoBlocks, function( data_pols_decomp )
    local numSimples,
          remaining,
          blocks,
          j,
          p,
          block,
          newElements,
          polynomial,
          value;

        numSimples := Length(data_pols_decomp); # Number of simples
        remaining  := [1..numSimples];          # Initially every simple is unclassified.
        blocks     := rec();
        # ============================================================
        # Construct the blocks.
        #
        # For the smallest unclassified j:
        #
        #     B_j = { p : t_{j,p}(1) <> 0 }.
        #
        # Then continue until every simple is classified.
        # ============================================================
        while Length(remaining) > 0 do
            # --------------------------------------------------------
            # Smallest unclassified simple.
            # --------------------------------------------------------
            j := remaining[1];
            block := [];
            # --------------------------------------------------------
            # Compute
            #
            #     t_{j,p}(1)
            #
            # by summing the coefficient vector of t_{j,p}.
            # --------------------------------------------------------
            for p in remaining do
                polynomial := data_pols_decomp[j].(String(p));
                value      := Sum(polynomial);
                if value <> 0 then
                    Add(block, p);
                fi;
            od;
            blocks.(String(j)) := block;
            for p in block do # Remove all simples belonging to this block.
                RemoveSet(remaining, p);
            od;
        od;
        return blocks;
end);


InstallGlobalFunction( QGNAG_ClassifySimplesIntoBlocksContiguous, function( data_pols_decomp )
    local numSimples,
          adjacency,
          p,
          q,
          polynomial_pq,
          polynomial_qp,
          visited,
          components,
          comp,
          queue,
          current,
          neighbor,
          blocks,
          blockIndex;

    numSimples := Length(data_pols_decomp);
    # Grafo simetrico: p ~ q  si  t_{p,q}(1) <> 0  o  t_{q,p}(1) <> 0
    adjacency := List( [1..numSimples], x -> [] );
    for p in [1..numSimples] do
        for q in [1..numSimples] do
            #if p <> q then
                polynomial_pq := data_pols_decomp[p].(String(q));
                polynomial_qp := data_pols_decomp[q].(String(p));
                if Sum(polynomial_pq) <> 0 or Sum(polynomial_qp) <> 0 then
                    Add( adjacency[p], q );
                fi;
            #fi;
        od;
    od;
    # vecinos directos de j.
    visited    := BlistList( [1..numSimples], [] );
    components := [];
    for p in [1..numSimples] do
        if not visited[p] then
            comp       := [];
            queue      := [p];
            visited[p] := true;
            while Length(queue) > 0 do
                current := Remove(queue, 1);
                Add(comp, current);
                for neighbor in adjacency[current] do
                    if not visited[neighbor] then
                        visited[neighbor] := true;
                        Add(queue, neighbor);
                    fi;
                od;
            od;
            Sort(comp);
            Add(components, comp);
        fi;
    od;
    # Ordenar los bloques por su elemento minimo (orden j_1 < j_2 < ... )
    # e indexar consecutivamente.
    Sort( components, function(a,b) return a[1] < b[1]; end );
    blocks     := rec();
    blockIndex := 1;
    for comp in components do
        blocks.(String(blockIndex)) := comp;
        blockIndex := blockIndex + 1;
    od;
    return blocks;
end);


InstallGlobalFunction( QGNAG_LoadBlockClassificationToLaTeX, function( filename, block_classification, SimpleNames )
    local out,
          blockNames,
          block,
          blockIndex,
          p,
          sNamesL,
          first;

    out := OutputTextFile(filename, false);
    
    AppendTo( out, "\\subsection{Separation into blocks}\n\n" );
    AppendTo( out, "Evaluate at $\\boldsymbol{q}=1$ to obtain the " );
    AppendTo( out, "ordinary multiplicities\n" );
    AppendTo( out, "\\[\n" );
    AppendTo( out, "t_{j,p}(1)");
    AppendTo( out, " = \\sum_{d=0}^{N_p} f_{p,d}^{j}.\n" );
    AppendTo( out, "\\]\n\n" );
    AppendTo( out, "The simple modules are partitioned into blocks according " );
    AppendTo( out, "to the non-vanishing of these ordinary multiplicities. " );
    AppendTo( out, "Starting with the smallest unclassified index $j$, we " );
    AppendTo( out, "define\n\n" );
    AppendTo( out, "\\[\n" );
    AppendTo( out, "B_j = \\{p : t_{j,p}(1) \\neq 0\\}.\n" );
    AppendTo( out, "\\]\n\n" );
    AppendTo( out, "The procedure is continued until every simple module " );
    AppendTo( out, "belongs to exactly one block.\n\n" );
    AppendTo( out, "\\begin{table}[ht]\n");
    AppendTo( out, "\\centering\n" );
    AppendTo( out, "\\begin{tabular}{c|c|l}\n" );
    AppendTo( out, "\\text{Block} & " );
    AppendTo( out, "\\text{Indices} & " );
    AppendTo( out, "\\text{Simple }D(H)\\text{-modules} " );
    AppendTo( out, "\\\\\\hline\n" );
    # ============================================================
    # Blocks
    # ============================================================
    blockNames := List(RecNames(block_classification), Int);
    sNamesL := List( SimpleNames, QGNAG_ExtractTuple);
    Sort(blockNames);
    for blockIndex in [1..Length(blockNames)] do
        block := block_classification.( blockNames[blockIndex] );
        # --------------------------------------------------------
        # Block name
        # --------------------------------------------------------
        AppendTo( out, "$B_{", String(blockIndex), "}$ & " );
        # --------------------------------------------------------
        # Indices
        # --------------------------------------------------------
        AppendTo(out, "$\\{");
        first := true;
        for p in block do
            if not first then
                AppendTo(out, ",\\ ");
            fi;
            AppendTo( out, String(p) );
            first := false;
        od;
        AppendTo(out, "\\}$ & ");
        # --------------------------------------------------------
        # Simple names
        # --------------------------------------------------------
        first := true;
        for p in block do
            if not first then
                AppendTo(out, ",\\ ");
            fi;
            AppendTo( out, "$L", sNamesL[p], "$");
            first := false;
        od;
        AppendTo( out, " \\\\\n" );
    od;
    # ============================================================
    # Finish table
    # ============================================================
    AppendTo( out, "\\end{tabular}\n" );
    AppendTo( out, "\\caption{Block decomposition of the simple " );
    AppendTo( out, "$D(H)$-modules.}\n" );
    AppendTo( out, "\\label{tab:block-decomposition}\n" );
    AppendTo( out, "\\end{table}\n\n" );
    CloseStream(out);
end);



InstallGlobalFunction( QGNAG_LoadAllTPolynomialsToLaTeX, function( filename, data_record_data_decomp, epsilon_and_coeffs, SimpleNames )
    local
        out,
        NuVectorNames,
        epsilon,
        coefficients,
        T,
        p,
        j,
        d,
        k,
        name,
        brace,
        comma,
        pName,
        dName,
        coeff,
        terms,
        term,
        firstTerm,
        theta,
        numShifts,
        shiftCounts,
        simpleName,
        shiftData,
        closebrace;

    out        := OutputTextFile(filename, false);
    # ============================================================
    # The admissible shifted vectors
    # ============================================================
    NuVectorNames := QGNAG_NuVectorNames(data_record_data_decomp);
    shiftData     := []; 
    theta         := Length(epsilon_and_coeffs);    # Number of simples
    for p in [1..theta] do     # Number of admissible shifts for each p.
        shiftData[p] := QGNAG_AllShiftedVectorsLeft( [ data_record_data_decomp[p] ] );
    od;
    shiftCounts := List( shiftData, Length );
    numShifts   := Length(epsilon_and_coeffs[1].coefficients);
    Print("Length(nu) = ", numShifts, "\n"); # Number of shifts for each simple.
    Print("Shift counts = ", shiftCounts, "\n");
    # ============================================================
    # T[p][j][d+1] = f_{p,d}^j
    #
    # p = simple appearing in the shifted vectors
    # j = Verma character epsilon_j
    # d = shift
    # ============================================================
    T := [];
    for p in [1..theta] do
        T[p] := [];
        for j in [1..theta] do
            T[p][j] := [];
            # We only need the shifts which actually occur
            # for the simple p.
            for d in [0..shiftCounts[p]-1] do
                T[p][j][d+1] := 0;
            od;
        od;
    od;
    # ============================================================
    # Compute the coefficients for every epsilon_j
    # ============================================================
    for j in [1..theta] do
        epsilon      := epsilon_and_coeffs[j].vector;
        coefficients := epsilon_and_coeffs[j].coefficients;
        if Length(coefficients) <> numShifts then
            Error( "Unexpected number of coefficients: ", Length(coefficients),  " instead of ", numShifts );
        fi;
        # ----------------------------------------------------
        # Each coefficient corresponds to exactly one
        # shifted vector nu_{p,d}.
        # ----------------------------------------------------
        for k in [1..numShifts] do
            coeff := coefficients[k];
            if coeff <> 0 then
                name := NuVectorNames[k];
                # Expected format:
                #
                #     \nu_{p,d}
                #
                # Extract p and d.
                brace := Position(name, '{');
                comma := Position(name, ',');
                pName := Int( name{ [brace+1..comma-1] } );
                dName := Int( name{ [comma+1..Length(name)-1] } );
                T[pName][j][dName+1] := T[pName][j][dName+1] + coeff;
            fi;
        od;
    od;
    AppendTo( out, "\\section{Polynomials $t_{j,p}(\\boldsymbol{q})$}\n\n" ); # Section
    AppendTo( out, "\\[\nt_{j,p}(\\boldsymbol{q}) = \\sum_{d} f_{p,d}^{j}\\boldsymbol{q}^{-d}\n\\]\n\n"); # Formula
    # ============================================================
    # Table
    #
    # Rows: j = 1,...,8
    # Columns: p = 1,...,8
    #
    # Entry:
    #
    #     t_{j,p}(q)
    #
    # ============================================================
    AppendTo( out, "\\[\n" );
    AppendTo( out, "\\begin{array}{c|c" );
    for p in [1..theta] do
        AppendTo(out, "|c");
    od;
    AppendTo( out, "}\n" );
    # Header
    AppendTo( out, "j & \\text{Simple}" );
    for p in [1..theta] do
        AppendTo( out, " & t_{j,", String(p), "}(\\boldsymbol{q})" );
    od;
    AppendTo( out, " \\\\\\hline\n");
    # ============================================================
    # Rows
    # ============================================================
    for j in [1..theta] do
        AppendTo( out, String(j), " & ", SimpleNames[j] );
        for p in [1..theta] do
            terms := [];
            firstTerm := true;
            for d in [0..shiftCounts[p]-1] do
                coeff := T[p][j][d+1];
                if coeff <> 0 then
                    # ------------------------------------------------
                    # Construct q^d
                    # ------------------------------------------------
                    if d = 0 then
                        if coeff = 1 then
                            term := "1";
                        elif coeff = -1 then
                            term := "-1";
                        else
                            term := String(coeff);
                        fi;
                    elif d = 1 then
                        if coeff = 1 then
                            term := "\\boldsymbol{q}";
                        elif coeff = -1 then
                            term := "-\\boldsymbol{q}";
                        else
                            term := Concatenation( String(coeff), "\\,\\boldsymbol{q}" );
                        fi;
                    else
                        if coeff = 1 then
                            term := Concatenation( "\\boldsymbol{q}^{-", String(d), "}" );
                        elif coeff = -1 then
                            term := Concatenation( "-\\boldsymbol{q}^{-", String(d), "}" );
                        else
                            term := Concatenation( String(coeff), "\\,\\boldsymbol{q}^{-", String(d), "}" );
                        fi;
                    fi;
                    # ------------------------------------------------
                    # Add sign between terms
                    # ------------------------------------------------
                    if not firstTerm then
                        if coeff > 0 then
                            term := Concatenation( "+ ", term );
                        fi;
                    fi;
                    Add(terms, term);
                    firstTerm := false;
                fi;
            od;
            if Length(terms) = 0 then
                AppendTo(out, " & 0");
            else
                AppendTo( out, " & ", JoinStringsWithSeparator(terms, " ") );
            fi;
        od;
        AppendTo( out, " \\\\\n");
    od;
    AppendTo( out, "\\end{array}\n");
    AppendTo( out, "\\]\n" );
    CloseStream(out);
end);


# quantummatrix

