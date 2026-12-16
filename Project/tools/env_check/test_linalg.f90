program test_linalg
  implicit none
  integer, parameter :: dp = selected_real_kind(15, 307)
  complex(dp) :: A(3,3), Ainv(3,3), Prod(3,3)
  complex(dp) :: H(2,2), V(2,2)
  real(dp) :: eval(2), err_inv, err_eig
  integer :: i, j

  ! 1. Test 3x3 complex matrix inversion (simulates NEGF Green's function)
  A = reshape([ &
       cmplx(4.0_dp, -0.1_dp, dp), cmplx(-1.0_dp,  0.2_dp, dp), cmplx(0.0_dp,  0.0_dp, dp), &
       cmplx(-1.0_dp, -0.2_dp, dp), cmplx(4.0_dp, -0.1_dp, dp), cmplx(-1.0_dp,  0.3_dp, dp), &
       cmplx(0.0_dp,  0.0_dp, dp), cmplx(-1.0_dp, -0.3_dp, dp), cmplx(4.0_dp, -0.1_dp, dp)  &
       ], [3,3])

  call cmat_inv(3, A, Ainv)
  Prod = matmul(A, Ainv)

  err_inv = 0.0_dp
  do i = 1, 3
    do j = 1, 3
      if (i == j) then
        err_inv = max(err_inv, abs(Prod(i,j) - cmplx(1.0_dp, 0.0_dp, dp)))
      else
        err_inv = max(err_inv, abs(Prod(i,j)))
      end if
    end do
  end do

  ! 2. Test 2x2 Hermitian eigensolver (simulates gapped graphene H(k))
  H(1,1) = cmplx( 0.5_dp, 0.0_dp, dp)
  H(2,2) = cmplx(-0.5_dp, 0.0_dp, dp)
  H(1,2) = cmplx( 1.2_dp, -0.9_dp, dp)
  H(2,1) = conjg(H(1,2))

  call herm2_eigh(H, eval, V)
  err_eig = maxval(abs(matmul(H, V(:,1)) - eval(1)*V(:,1)))
  err_eig = max(err_eig, maxval(abs(matmul(H, V(:,2)) - eval(2)*V(:,2))))

  print '(A,ES12.4)', 'Complex 3x3 inversion max error : ', err_inv
  print '(A,2F10.6)', 'Hermitian 2x2 eigenvalues       : ', eval(1), eval(2)
  print '(A,ES12.4)', 'Hermitian 2x2 eigen residual    : ', err_eig

  if (err_inv > 1.0e-12_dp .or. err_eig > 1.0e-12_dp) then
    stop 1
  end if
  print '(A)', 'PASS: Fortran complex linalg kernels verified.'

contains

  subroutine cmat_inv(n, mat, inv)
    integer, intent(in) :: n
    complex(dp), intent(in) :: mat(n,n)
    complex(dp), intent(out) :: inv(n,n)
    complex(dp) :: aug(n, 2*n), tmp(2*n), factor, piv
    integer :: i, k, piv_row
    real(dp) :: max_val

    aug = cmplx(0.0_dp, 0.0_dp, dp)
    aug(:, 1:n) = mat
    do i = 1, n
      aug(i, n+i) = cmplx(1.0_dp, 0.0_dp, dp)
    end do

    do k = 1, n
      piv_row = k
      max_val = abs(aug(k,k))
      do i = k+1, n
        if (abs(aug(i,k)) > max_val) then
          max_val = abs(aug(i,k))
          piv_row = i
        end if
      end do
      if (max_val < 1.0e-15_dp) stop 'Singular matrix in cmat_inv'
      if (piv_row /= k) then
        tmp = aug(k,:)
        aug(k,:) = aug(piv_row,:)
        aug(piv_row,:) = tmp
      end if

      piv = aug(k,k)
      aug(k,:) = aug(k,:) / piv
      do i = 1, n
        if (i /= k) then
          factor = aug(i,k)
          aug(i,:) = aug(i,:) - factor * aug(k,:)
        end if
      end do
    end do
    inv = aug(:, n+1:2*n)
  end subroutine cmat_inv

  subroutine herm2_eigh(H, w, U)
    complex(dp), intent(in) :: H(2,2)
    real(dp), intent(out) :: w(2)
    complex(dp), intent(out) :: U(2,2)
    real(dp) :: a, d, r, half_diff, lam1, lam2
    complex(dp) :: b
    real(dp) :: norm1, norm2

    a = real(H(1,1), dp)
    d = real(H(2,2), dp)
    b = H(1,2)
    half_diff = 0.5_dp * (a - d)
    r = sqrt(half_diff**2 + real(b * conjg(b), dp))
    lam1 = 0.5_dp * (a + d) - r
    lam2 = 0.5_dp * (a + d) + r
    w = [lam1, lam2]

    if (abs(b) < 1.0e-15_dp) then
      if (a <= d) then
        U = reshape([cmplx(1.0_dp,0.0_dp,dp), cmplx(0.0_dp,0.0_dp,dp), &
                     cmplx(0.0_dp,0.0_dp,dp), cmplx(1.0_dp,0.0_dp,dp)], [2,2])
      else
        U = reshape([cmplx(0.0_dp,0.0_dp,dp), cmplx(1.0_dp,0.0_dp,dp), &
                     cmplx(1.0_dp,0.0_dp,dp), cmplx(0.0_dp,0.0_dp,dp)], [2,2])
      end if
      return
    end if

    U(1,1) = b
    U(2,1) = cmplx(lam1 - a, 0.0_dp, dp)
    norm1 = sqrt(real(sum(U(:,1) * conjg(U(:,1))), dp))
    U(:,1) = U(:,1) / norm1

    U(1,2) = b
    U(2,2) = cmplx(lam2 - a, 0.0_dp, dp)
    norm2 = sqrt(real(sum(U(:,2) * conjg(U(:,2))), dp))
    U(:,2) = U(:,2) / norm2
  end subroutine herm2_eigh

end program test_linalg
