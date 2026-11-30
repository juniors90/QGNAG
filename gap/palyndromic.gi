#
# payndormic.gi
#

#############################################################################
##
#F  QGNAG_HilbertSectionToLaTeX( <filename>, <data_record_data_decomp>, <names>,
##                               <SimplesMn> [ : families := <list> ] )
##
##  Writes to <filename> the subsection "Hilbert series" of the paper:
##  the Lemma with Lambda_L and Lambda_V and the Proposition with the
##  Hilbert series of L(lambda) for the remaining weights, grouped by family
##  and by equal series.
##
##  <data_record_data_decomp>[i] is the decomposition data of the weight i, as
##  returned by QGNAG_SimpleVermaModuleDecomposition.  <names>[i] is the LaTeX
##  name of the simple module i (SimpleNames) and <SimplesMn> is the list of
##  the simple modules.  The function computes by itself:
##    degreeofreps  the dimensions, DegreeOfRepresentation( SimplesMn[i].simple );
##    tau           QGNAG_PermutationVarChars( <data_record_data_decomp> );
##    data_rec_info Permuted( List( <data_record_data_decomp>,
##                                  QGNAG_PrepareDecomposition ), tau ).
##                  data_rec_info[i] is the record of the weight i: its
##                  components are the negative degrees (as strings) and each
##                  one holds a list of pairs [ multiplicity, index of the
##                  simple module ];
##    pals          QGNAG_HilbertSeriesIsPalindromic( <data_record_data_decomp>,
##                  degreeofreps ); pals[i] = true if H(lambda_i) is palindromic.
##
##  Lambda_L = weights whose L(lambda) lives in one degree.
##  Lambda_V = weights whose L(lambda) has all the degrees (simple Verma).
##  Groups are ordered by their first weight; weights inside a group by
##  position.
##
##  Families.  The Proposition is organized by families of weights.  The option
##  families is a list with one entry [ id, symbol, style, with_subset ] or
##  [ id, symbol, style, with_subset, match ] for each family, in the order in
##  which they are written:
##    id           name of the family (a component of the result);
##    symbol       used in Lambda_<symbol>;
##    style        "A" writes the series of each group in a displayed formula,
##                 "B" in an align* environment;
##    with_subset  if true, style "A" adds \subset Lambda_<symbol>' to each group;
##    match        a weight belongs to the first family whose match string occurs
##                 in its name (by default match = symbol).
##  By default the families are those of the tetrahedron: tau, rho, chi and eta.
##
##  Returns a record with the data of the section: L, V, groups, dims,
##  palindromic (true if all the series are palindromic) and pals.
##
