![Build Status](https://github.com/juniors90/QGNAG/actions/workflows/CI.yml/badge.svg)
![Docs Status](https://github.com/juniors90/QGNAG/actions/workflows/docs.yml/badge.svg)
[![codecov](https://codecov.io/gh/juniors90/QGNAG/graph/badge.svg?token=FWGGKQ46IC)](https://codecov.io/gh/juniors90/QGNAG)
[![issues](https://img.shields.io/github/issues/juniors90/QGNAG?color=teal)](https://github.com/juniors90/QGNAG/issues)
[![GitHub contributors](https://img.shields.io/github/contributors/juniors90/QGNAG?color=green)](https://github.com/juniors90/QGNAG/graphs/contributors)
[![Forks](https://img.shields.io/github/forks/juniors90/QGNAG)](https://github.com/juniors90/QGNAG/stargazers)
[![star](https://img.shields.io/github/stars/juniors90/QGNAG?color=yellow)](https://github.com/juniors90/QGNAG/network/members)

# The GAP package QGNAG

TODO: add a description of your package; perhaps also instructions how how to
install and use it, resp. where to find out more



https://github.com/agustingarcia8

## GAP files

All the GAP files used for our computations are stored in [https://github.com/juniors90/QGNAG/tree/main/gap](https://github.com/juniors90/QGNAG/tree/main/gap), together with the corresponding documentation.
The most relevant ones are

- `affinedouble.gi`: computes the Gr\"obner basis for the Nichols algebra $\mathfrak{B}(\Aff(4,\omega),-1)$. 
- `fusion.gi`: computes the fusion rules of the simple $\Dd$-modules $\lambda\in\Lambda$.
- `socle.gi`: defines the Verma module $\V(\lambda)$ and computes the socle $\Ss(\lambda)\subset \V(\lambda)$. 
	It also calculates $\dim \Ss(\lambda)$, determines the characters $\car\Ss(\lambda)$ and defines the top-to-bottom permutation $\p\colon\Lambda\to\Lambda$. It also computes its Hilbert series $\tilde{\H}(\lambda)$ and checks whether it is palindromic.
- `quantumpols.gi`: expresses the Verma characters $\car\V(\mu)$ in terms of the irreducible characters $\car\L(\lambda)$, $\lambda,\mu\in\Lambda$. It also inverts this relation expressing $\car\L(\lambda)$ as a combination of the $\car\V(\mu)$.
- `braided.gi`: checks if $\p$ is compatible with the fusion rules in $\Rep\Dd$.
- `blocks.gi`: defines an equivalence relation between the weights and splits the category $\Rep\D$ into blocks.


## Contributors

Credits goes to these peoples:

<a href="https://github.com/juniors90/QGNAG/graphs/contributors">
  <img src="https://contrib.rocks/image?repo=juniors90/QGNAG" />
</a>


https://hub.bids.mybinder.org/user/juniors90-qgnag-sci7ht3s/notebooks/qgnag/examples/TETRAHEDRON/KAZHDANLUSZTIG/unified/Kazhdan-Lusztig_unificado.ipynb

https://mybinder.org/v2/gh/juniors90/QGNAG/HEAD?urlpath=notebooks%2Fqgnag%2Fexamples%2FTETRAHEDRON%2FKAZHDANLUSZTIG%2Funified%2FKazhdan-Lusztig_unificado.ipynb


## License

TODO: Provide information on the license of your package. A license is
important as it determines who has a right to distribute your package. The
"default" license to consider is GNU General Public License v2 or later, as
that is the license of GAP itself.


Matemática
10. The estimate of Lemma 4 is sharp, as the example in Section 5 shows.
Realiza el Movimiento 4, paso C: evalúa el resultado. ( T )
11. This extends the result obtained in [7] for compact manifolds to the non-compact case.
Realiza el Movimiento 3: informa un resultado sin relacionarlo con otros trabajos. ( F )
12. It would be interesting to know whether the same estimate holds in higher dimensions.
Realiza el Movimiento 5: señala una limitación del estudio. ( F )


Movimientos y pasos de la sección Discusión       Movimiento Pasos y función

1. Información de contexto   Recuerda el objetivo, la metodología o la relevancia del estudio.
2. Resumen de los resultados Presenta en conjunto los resultados principales.
3. Informe de un resultado   Presenta el resultado que se va a comentar.
4. Comentario del resultado  A. Explicar el resultado, con una o más explicaciones alternativas.
                             B. Comparar el resultado con la literatura: acuerdo o desacuerdo.
                             C. Evaluar la importancia o la confiabilidad del resultado propio, o la de un resultado ajeno a la luz del propio.
5. Evaluación del estudio    Señala limitaciones, relevancia o ventajas metodológicas.
6. Implicancias              Sugiere investigación futura, aplicaciones o implicancias para la práctica.



Matemática
It seems likely that - The reason that - We do not know whether - may be due to - In view of this
result - It would be an interesting problem to - was quite surprising, since - is therefore best
possible - 
Remark 3.1. (1) (We proved that) the minimum degree is required to be at least three is to
ensure that the graph obtained after deleting v remains connected. (2) The bound of Theorem
3 is attained by every cycle of even order and ________________. (3) ________________ we
can say that the upper bound given in [5] is not sharp for graphs of order at least eight. (4)
________________ the same bound holds for graphs with minimum degree two.

6. Concluding remarks. (5) In this paper we considered the domination number of connected
graphs with minimum degree at least three. (6) ________________ it is bounded above by a
linear function of the order. (7) This result ________________ the corresponding problem is
notoriously hard for directed graphs. (8) ________________ the bound remains true for graphs
with minimum degree two, at least in the planar case, but we have not been able to find a proof.
(9) ________________ characterize the graphs for which equality holds. (10) The parameter
studied here seems to have applications in the design of sensor networks.


Matemática
7. We expect the same argument to work in higher dimensions.
    → The same argument ...
8. It is impossible that the sequence diverges, since it is bounded and monotone.
   → The sequence ...


socle.gi: 
- define el módulo de Verma V(λ) y                   # AlgebraModule
- calcula el socle S(λ) ⊂ V(λ).                      # SubAlgebraModule
- También calcula dim S(λ),                          # Dimension
- determina los caracteres char S(λ) y
- define la permutación de arriba abajo p : Λ → Λ.
- Además, calcula su serie de Hilbert H̃(λ) y
- comprueba si es palindrómica.