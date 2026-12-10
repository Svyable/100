"""Author-side exact checks for the SIC phase-correlation threshold."""
import sympy as S


def zero(expr):
    return S.simplify(S.expand_complex(expr)) == 0


def check_matrix(mat):
    assert all(zero(x) for x in mat)


def verify(E):
    d, N = E.shape
    assert N == d*d
    C = S.simplify(E.H*E)
    check_matrix(C*C-d*C)
    for i in range(N):
        for j in range(N):
            assert zero(C[i,j]*S.conjugate(C[i,j]) - (1 if i == j else S.Rational(1,d+1)))
    s = S.sqrt(d+1)
    v = 1-(s-1)**2/N
    U = s*C+(1-s)*S.eye(N)
    for x in U:
        assert zero(x*S.conjugate(x)-1)
    check_matrix(U*U.H/N-v*C-(1-v)*S.eye(N))
    b = (1+(N-1)/s)**2/d**3
    assert zero(b-v-(1-v)/d)
    assert zero((1-v)*(1-S.Rational(1,d))-(1-b))
    # Negative control: an off-diagonal modulus mutation must fail the SIC check.
    bad = S.Matrix(C)
    bad[0,1] = bad[1,0] = 0
    assert not zero(bad[0,1]*S.conjugate(bad[0,1])-S.Rational(1,d+1))
    print(f'PASS d={d}: v={S.simplify(v)}, b={S.simplify(b)}; mutation detected')


def main():
    w = (-1+S.I*S.sqrt(3))/2
    E2 = S.Matrix.hstack(S.Matrix([1,0]), *[S.Matrix([1,S.sqrt(2)*w**k])/S.sqrt(3) for k in range(3)])
    E3 = S.Matrix.hstack(*[S.Matrix(v)/S.sqrt(2) for k in range(3) for v in [(0,1,-w**k),(-w**k,0,1),(1,-w**k,0)]])
    verify(E2)
    verify(E3)
    r,t = S.symbols('r t', positive=True)
    q = t+(r*r-t*t)/(2*t)-(r*r-t*t)**2/(2*t*(1+t)**2)
    assert S.cancel(q-r-(1-r)*(r-t)**2*(r+1+2*t)/(2*t*(1+t)**2)) == 0
    print('PASS interpolation factorization')


if __name__ == '__main__':
    main()
