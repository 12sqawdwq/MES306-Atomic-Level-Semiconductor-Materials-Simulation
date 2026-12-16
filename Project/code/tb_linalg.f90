module tb_linalg
  use tb_params, only: dp
  implicit none

contains

  subroutine cmat_inv(n, mat, inv)
    integer, intent(in) :: n
    complex(dp), intent(in) :: mat(n, n)
    complex(dp), intent(out) :: inv(n, n)
#ifdef USE_LAPACK
    integer :: ipiv(n), info, lwork
    complex(dp), allocatable :: work(:)
    complex(dp) :: qwork(1)
    external :: zgetrf, zgetri

    inv = mat
    call zgetrf(n, n, inv, n, ipiv, info)
    if (info /= 0) then
      print '(A,I6)', 'LAPACK zgetrf failed with info=', info
      stop 1
    end if
    call zgetri(n, inv, n, ipiv, qwork, -1, info)
    lwork = max(1, int(real(qwork(1), dp)))
    allocate(work(lwork))
    call zgetri(n, inv, n, ipiv, work, lwork, info)
    deallocate(work)
    if (info /= 0) then
      print '(A,I6)', 'LAPACK zgetri failed with info=', info
      stop 1
    end if
#else
    complex(dp) :: aug(n, 2*n), tmp(2*n), piv, factor
    integer :: i, k, piv_row
    real(dp) :: max_val

    aug = cmplx(0.0_dp, 0.0_dp, dp)
    aug(:, 1:n) = mat
    do i = 1, n
      aug(i, n + i) = cmplx(1.0_dp, 0.0_dp, dp)
    end do

    do k = 1, n
      piv_row = k
      max_val = abs(aug(k, k))
      do i = k + 1, n
        if (abs(aug(i, k)) > max_val) then
          max_val = abs(aug(i, k))
          piv_row = i
        end if
      end do
      if (max_val < 1.0e-15_dp) then
        print '(A)', 'Error: singular matrix in cmat_inv'
        stop 1
      end if
      if (piv_row /= k) then
        tmp = aug(k, :)
        aug(k, :) = aug(piv_row, :)
        aug(piv_row, :) = tmp
      end if

      piv = aug(k, k)
      aug(k, :) = aug(k, :) / piv
      do i = 1, n
        if (i /= k) then
          factor = aug(i, k)
          if (abs(factor) > 0.0_dp) then
            aug(i, :) = aug(i, :) - factor * aug(k, :)
          end if
        end if
      end do
    end do

    inv = aug(:, n + 1:2*n)
#endif
  end subroutine cmat_inv

  subroutine herm2_eigh(H, w, U)
    complex(dp), intent(in) :: H(2, 2)
    real(dp), intent(out) :: w(2)
    complex(dp), intent(out) :: U(2, 2)
    real(dp) :: a, d, r, half_diff, lam1, lam2, n1, n2
    complex(dp) :: b

    a = real(H(1, 1), dp)
    d = real(H(2, 2), dp)
    b = H(1, 2)
    half_diff = 0.5_dp * (a - d)
    r = sqrt(half_diff**2 + real(b * conjg(b), dp))
    lam1 = 0.5_dp * (a + d) - r
    lam2 = 0.5_dp * (a + d) + r
    w = [lam1, lam2]

    if (abs(b) < 1.0e-15_dp) then
      if (a <= d) then
        U = reshape([cmplx(1.0_dp, 0.0_dp, dp), cmplx(0.0_dp, 0.0_dp, dp), &
                     cmplx(0.0_dp, 0.0_dp, dp), cmplx(1.0_dp, 0.0_dp, dp)], [2, 2])
      else
        U = reshape([cmplx(0.0_dp, 0.0_dp, dp), cmplx(1.0_dp, 0.0_dp, dp), &
                     cmplx(1.0_dp, 0.0_dp, dp), cmplx(0.0_dp, 0.0_dp, dp)], [2, 2])
      end if
      return
    end if

    U(1, 1) = b
    U(2, 1) = cmplx(lam1 - a, 0.0_dp, dp)
    n1 = sqrt(real(sum(U(:, 1) * conjg(U(:, 1))), dp))
    U(:, 1) = U(:, 1) / n1

    U(1, 2) = b
    U(2, 2) = cmplx(lam2 - a, 0.0_dp, dp)
    n2 = sqrt(real(sum(U(:, 2) * conjg(U(:, 2))), dp))
    U(:, 2) = U(:, 2) / n2
  end subroutine herm2_eigh

end module tb_linalg
