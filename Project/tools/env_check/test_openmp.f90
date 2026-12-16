program test_openmp
  use omp_lib
  implicit none
  integer, parameter :: dp = selected_real_kind(15, 307)
  integer, parameter :: nk = 800
  integer :: ix, iy, nthreads
  real(dp) :: kx, ky, acc, t0, t1, pi, fk
  real(dp), parameter :: eta = 0.05_dp

  pi = acos(-1.0_dp)
  acc = 0.0_dp
  t0 = omp_get_wtime()

  !$omp parallel do default(shared) private(ix,iy,kx,ky,fk) reduction(+:acc) schedule(static)
  do ix = 1, nk
    kx = -pi + 2.0_dp * pi * real(ix - 1, dp) / real(nk, dp)
    do iy = 1, nk
      ky = -pi + 2.0_dp * pi * real(iy - 1, dp) / real(nk, dp)
      fk = 2.0_dp * cos(kx) + 2.0_dp * cos(ky)
      acc = acc + eta / (pi * (fk*fk + eta*eta))
    end do
  end do
  !$omp end parallel do

  t1 = omp_get_wtime()
  !$omp parallel
  !$omp single
  nthreads = omp_get_num_threads()
  !$omp end single
  !$omp end parallel

  print '(A,I3,A,F14.8,A,F8.4,A)', 'Threads=', nthreads, '  Sum=', acc / real(nk*nk, dp), '  Time=', t1 - t0, ' s'
end program test_openmp
