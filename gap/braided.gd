#############################################################################
##
#W  socle.gd                                    QGNAG
##
##  Declarations: the top-to-bottom permutation of the weights and the test
##  of its compatibility with the fusion rules of Rep D(G).
##
#############################################################################

#! @Chapter Top-to-bottom permutation and fusion rules
#! @Section The top-to-bottom permutation

#! @Section Compatibility with the fusion rules
#!
#! The tensor product of two simple modules of <M>D(G)</M> decomposes as
#! <M>M_a\otimes M_b=\bigoplus_{c}N_{a,b}^{c}\,M_c</M>. A permutation <M>\sigma</M> of the weights is
#! <E>compatible with the fusion rules</E> if
#! <M>N_{\sigma(a),\sigma(b)}^{\sigma(c)}=N_{a,b}^{c}</M> for all <M>a,b,c</M>. The functions of this section check this
#! condition, in particular for the top-to-bottom permutation <C>p</C>.
#!
#! <B>What they read.</B> <C>Simples</C> is the list of the simple modules, in the format of <C>SimplesMn</C> (the format
#! that <C>QGNAG_TensorProductOfSimples</C> and <C>QGNAG_RepresentationMatrices</C> read, with the representation of
#! <M>G</M> in the component <C>.simple</C>), and <C>sigma</C> is a permutation of <C>[1..Length(Simples)]</C>; the index
#! <M>\sigma(a)</M> is <C>a^sigma</C>. The multiplicities are computed with <C>QGNAG_DimHomAModules</C>.

#! @Description
#!  Checks whether <A>sigma</A> is compatible with the fusion rules of <A>Simples</A>, and returns the list of the failures.
#!  The first simple module is assumed to be the trivial module, so the pairs with <M>a=1</M> are skipped; and only the pairs
#!  with <M>a\leq b</M> are tested, since the tensor product is symmetric.
#!
#!  For each pair <M>(a,b)</M> the function computes the representation matrices of <M>M_a\otimes M_b</M> and of
#!  <M>M_{\sigma(a)}\otimes M_{\sigma(b)}</M>. If the two dimensions are different, it records a failure of type
#!  <C>"dimension"</C> and goes to the next pair. Otherwise, for every simple module <M>M_c</M> it compares the multiplicity of
#!  <M>M_c</M> in <M>M_{\sigma(a)}\otimes M_{\sigma(b)}</M> with the multiplicity of <M>M_{\sigma^{-1}(c)}</M> in
#!  <M>M_a\otimes M_b</M>; at the first <M>c</M> where they are different it records a failure of type
#!  <C>"multiplicity"</C> and goes to the next pair. The loop over <M>c</M> also stops as soon as the multiplicities found
#!  account for the whole dimension of the tensor product.
#!
#!  Every failure is a record. All of them have the components <C>type</C>, <C>a</C> and <C>b</C>. A failure of type
#!  <C>"multiplicity"</C> also has the components <C>c</C>, <C>mult_sigma</C> (the multiplicity of <M>M_c</M> in
#!  <M>M_{\sigma(a)}\otimes M_{\sigma(b)}</M>) and <C>mult</C> (the multiplicity of <M>M_{\sigma^{-1}(c)}</M> in
#!  <M>M_a\otimes M_b</M>). The result is the empty list if and only if <A>sigma</A> is compatible with the fusion rules.
#!  The function also prints one line for every failure when it finds it:
#!  <C>Dimension mismatch: a = 2, b = 3.</C> or <C>Mismatch: a = 2, b = 2, c = 1, 1 &lt;&gt; 0</C>
#!  (the last two numbers are <C>mult_sigma</C> and <C>mult</C>).
#! @BeginLog
#!  gap> failures := QGNAG_PermutationFusion( p, SimplesMn );;
#! @EndLog
#! @Arguments sigma, Simples
#! @Returns the list of failures, which is empty if <A>sigma</A> preserves the fusion rules
DeclareGlobalFunction( "QGNAG_PermutationFusion" );

#! @Description
#!  Runs <C>QGNAG_PermutationFusion</C> on <A>sigma</A> and <A>Simples</A> and prints a report.
#!  If there are no failures it prints a banner with <C>Permutation fusion test: PASSED</C> and the line
#!  <C>The permutation preserves all fusion rules.</C>, and returns <K>true</K>.
#!  Otherwise it prints a banner with <C>Permutation fusion test: FAILED</C>, the number of failures and the details of each
#!  one (the pair <M>(a,b)</M> of a failure of type <C>"dimension"</C>; the triple <M>(a,b,c)</M> and the two multiplicities
#!  of a failure of type <C>"multiplicity"</C>), and returns <K>false</K>.
#! @BeginLog
#!  gap> QGNAG_TestPermutationFusion( p, SimplesMn );;
#! @EndLog
#! @Arguments sigma, Simples
#! @Returns <K>true</K> if <A>sigma</A> preserves the fusion rules and <K>false</K> otherwise
DeclareGlobalFunction( "QGNAG_TestPermutationFusion" );