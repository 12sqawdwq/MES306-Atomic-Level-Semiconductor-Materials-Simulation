PROGRAM BANDSTRUCTURE

IMPLICIT NONE

INTEGER, PARAMETER             :: dp = SELECTED_REAL_KIND(15,14)
INTEGER                        :: i, j, k, l
REAL (KIND=dp), ALLOCATABLE    :: ba(:,:) !Eigen value
REAL (KIND=dp)                 :: fm !Fermi energy
INTEGER                        :: nb !Number of eigen value
INTEGER                        :: np !Number of k point path
INTEGER                        :: nk !Number of k point
CHARACTER (LEN=100)            :: st

OPEN (UNIT=3, FILE='SiC.Band', STATUS='OLD')
OPEN (UNIT=4, FILE='bandstructure.dat', STATUS='UNKNOWN')

READ (UNIT=3, FMT=*) nb, i, fm
READ (UNIT=3, FMT=*)
READ (UNIT=3, FMT=*) np
nk = 0
DO i = 1, np, 1
   READ (UNIT=3, FMT='(a)') st
   st = ADJUSTL(st)
   j = INDEX (st, ' ')
   READ (UNIT=st(1:j), FMT=*) k
   nk = nk + k
END DO
ALLOCATE (ba(nb+4,nk))
DO i = 1, nk, 1
   READ (UNIT=3, FMT='(a)') st
   st = ADJUSTL(st)
   j = INDEX (st, ' ')
   READ (UNIT=st(1+j:), FMT=*) ba(1:3,i)
   READ (UNIT=3, FMT=*) ba(5:,i)
END DO
ba(4,1) = 0.0d0
DO i = 2, nk, 1
   ba(4,i) = ba(4,i-1)+DSQRT((ba(1,i)-ba(1,i-1))**2+(ba(2,i)-ba(2,i-1))**2+(ba(3,i)-ba(3,i-1))**2)
END DO
DO i = 1, nb, 1
   DO j= 1, nk, 1
      WRITE (UNIT=4, FMT='(F20.15,3X,F20.15)') ba(4,j), ba(i+4,j) - fm
   END DO
   WRITE (UNIT=4, FMT=*)
END DO

DEALLOCATE (ba)

CLOSE (UNIT=3)
CLOSE (UNIT=4)

STOP
END PROGRAM BANDSTRUCTURE
