

InstallGlobalFunction( QGNAG_HSData, function( L, Simple, BasisNichols, NicholsGradingData)
    local all_data_deg,
          s_j,
          coeffs,
          dec,
          degrees_HP,
          idx_bi,
          bi,
          deg,
          data_deg,
          HScoeffs,
          S,
          BasisSubMod,
          DimNichols,
          verma_data,
          count,
          BasisMod;
    all_data_deg   := [];
    DimNichols     := Length(BasisNichols);
    BasisMod       := Basis(L);
    S              := SubAlgebraModule( L, List([1..Length(Simple.base)], i -> BasisMod[DimNichols * i]) );
    BasisSubMod    := Basis( S );
    for s_j in BasisSubMod do
        coeffs     := Coefficients(BasisMod, s_j);
        dec        := Filtered( [1..Length(coeffs)], i -> coeffs[i] <> 0);
        degrees_HP := List(dec, i -> [coeffs[i], RemInt(i, DimNichols)]);
        idx_bi     := First(degrees_HP)[2];
        if idx_bi = 0 then
            idx_bi := DimNichols;
        fi;
        bi         := BasisNichols[idx_bi];
        deg        := Length(bi[1][1]);
        data_deg   := First(NicholsGradingData, ell -> ell.graded_i = deg);
        Add( all_data_deg, data_deg );
    od;
    HScoeffs := List(NicholsGradingData, i ->
        rec( graded_i := i.graded_i, count := Number(all_data_deg, r -> r.graded_i = i.graded_i))
    );;
    verma_data := rec(
        HScoeffs := HScoeffs,
        VermaModule := L, 
        Socle       := S,
    );
    return verma_data;
end);





InstallGlobalFunction( QGNAG_PrintHS, function(verma_data)
    local poly_string;
    poly_string := JoinStringsWithSeparator(
        List(
            Filtered(verma_data.HScoeffs, r -> r.count <> 0),
                function(r)
                    if r.count = 1 then
                        return Concatenation("t^", String(r.graded_i));
                    else
                        if r.graded_i = 0 then
                            return String(r.count);
                        else
                            if r.graded_i = 1 then
                                return Concatenation(String(r.count), "t");
                            else
                                return Concatenation(String(r.count), "t^", String(r.graded_i));
                            fi;
                        fi;
                    fi;
                end),
            " + "
        );;
    Print(" Hilbert polynomial: H(t) = ", poly_string, ".\n");
end);

InstallGlobalFunction(QGNAG_HilbertSeriesToLaTeX, function(filename, verma_data)
    local out, poly_string, first, r, term;
    out := OutputTextFile(filename, false);
    AppendTo(out, "\\[\n");
    AppendTo(out, "H(t)=");
    first := true;
    for r in Filtered(verma_data.HScoeffs, x -> x.count <> 0) do
        if r.count = 1 then
            if r.graded_i = 0 then
                term := "1";
            elif r.graded_i = 1 then
                term := "t";
            else
                term := StringFormatted("t^{{{}}}", r.graded_i);
            fi;
        else
            if r.graded_i = 0 then
                term := String(r.count);
            elif r.graded_i = 1 then
                term := StringFormatted("{}t", r.count);
            else
                term := StringFormatted("{}t^{{{}}}", r.count, r.graded_i);
            fi;
        fi;
        if first then
            AppendTo(out, term);
            first := false;
        else
            AppendTo(out, " + ", term);
        fi;
    od;
    AppendTo(out, "\n\\]\n");
    CloseStream(out);
end);
