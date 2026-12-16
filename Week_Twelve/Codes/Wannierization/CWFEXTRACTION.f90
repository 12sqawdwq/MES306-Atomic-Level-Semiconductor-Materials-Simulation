!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
!This code is used to extracted the Hamiltonian matrix with closet wannier function (CWF) method. It!
!applies to the non-soc case. To run it, the '.dat', '.Band', 'CWF.Band' and '.CWF.Dis_vs_H' files  !
!are required. The output file is the band structure with CWF.                                      !
!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!

PROGRAM CWFEXTRACTION

IMPLICIT NONE

INTEGER, PARAMETER             :: dp = SELECTED_REAL_KIND(15,14)
INTEGER                        :: i, j, k
CHARACTER (LEN=100)            :: str1, str2
REAL (KIND=dp)                 :: reallaticeconstant(3,3) !Lattice constant in the real space
REAL (KIND=dp)                 :: reciprolaticeconstant(3,3) !Lattice constant in the reciprocal space
INTEGER                        :: hamiltoniansize !Size of the CWF hamiltonian matrix
INTEGER                        :: nkpath !Number of k point path for the band structure
INTEGER                        :: numkpoint !Total number of k point in the band structure
REAL (KIND=dp), ALLOCATABLE    :: kpoint(:,:) !Coordinate of k point in the band structure
REAL (KIND=dp), ALLOCATABLE    :: inter(:) !Variable to store the k point in the band structure
INTEGER                        :: numlincwf !Variable to store the number of data line in the '.CWF.Dis_vs_H' file
COMPLEX (KIND=dp), ALLOCATABLE :: hamiltonian(:,:) !Hamiltonian matrix with CWF method
INTEGER                        :: matrixindex(2) !Index of the matrix element
INTEGER, ALLOCATABLE           :: cwfdat1(:,:) !Variable to store the integer data part
REAL (KIND=dp), ALLOCATABLE    :: cwfdat2(:,:) !Variable to store the real data part
REAL (KIND=dp), ALLOCATABLE    :: val(:) !Array for transitting the Eigen value
INTEGER                        :: lda, lwork, info !Parameters in ZHEEV subroutine
REAL (KIND=dp), ALLOCATABLE    :: rwork(:) !Parameters in ZHEEV subroutine
COMPLEX (KIND=dp), ALLOCATABLE :: work(:) !Parameters in ZHEEV subroutine
REAL (KIND=dp), ALLOCATABLE    :: eigenvalue(:,:) !Eigenvalues on all k points
REAL (KIND=dp)                 :: pi !Constant pi

pi = DACOS(-1.0d0)

!File name
str1 = 'SiC_CWF'
!

!Reading the hamiltonian size and lattice constant in the reciprocal space and k point coordinate
str2 = TRIM(ADJUSTL(str1))//'.CWF.Band'
OPEN (UNIT=3, FILE=str2, STATUS='OLD')
READ (UNIT=3, FMT='(a)') str2
str2 = ADJUSTL(str2)
i = INDEX(str2,' ')
READ (str2(1:i), FMT=*) hamiltoniansize
CLOSE (UNIT=3)
str2 = TRIM(ADJUSTL(str1))//'.Band'
OPEN (UNIT=4, FILE=str2, STATUS='OLD')
READ (UNIT=4, FMT=*)
READ (UNIT=4, FMT=*)
READ (UNIT=4, FMT=*) nkpath
numkpoint = 0
DO i = 1, nkpath, 1
   READ (UNIT=4, FMT='(a)') str2
   str2 = ADJUSTL(str2)
   j = INDEX(str2,' ')
   READ (str2(1:j), FMT=*) k
   numkpoint = numkpoint+k
END DO
ALLOCATE (kpoint(3,numkpoint))
DO i = 1, numkpoint, 1
   READ (UNIT=4, FMT=*) k, kpoint(:,i)
   READ (UNIT=4, FMT=*)
END DO
CLOSE (UNIT=4)
OPEN (UNIT=7, FILE='output.log', STATUS='OLD', IOSTAT=i)
DO WHILE (i == 0)
         READ (UNIT=7, FMT='(a)', IOSTAT=i) str2
         str2 = ADJUSTL(str2)
         IF (str2(1:22) == 'lattice vectors (bohr)') THEN
            DO j = 1, 3, 1
               READ (UNIT=7, FMT='(a)') str2
               k = INDEX(str2, '=')
               READ (UNIT=str2(k+1:), FMT=*) reallaticeconstant(:,j)
            END DO
            READ (UNIT=7, FMT=*)
            DO j = 1, 3, 1
               READ (UNIT=7, FMT='(a)') str2
               k = INDEX(str2, '=')
               READ (UNIT=str2(k+1:), FMT=*) reciprolaticeconstant(:,j)
            END DO
            EXIT
         END IF
END DO
CLOSE (UNIT=7)
!reallaticeconstant = reallaticeconstant*5.2917721067121d-1
!reciprolaticeconstant = reciprolaticeconstant*1.889726125453507
DO i = 1, numkpoint, 1
   kpoint(:,i) = MATMUL(reciprolaticeconstant,kpoint(:,i))
END DO
!
!Reading the CWF Hamiltonian matrix file
str2 = TRIM(ADJUSTL(str1))//'.CWF.Dis_vs_H'
OPEN (UNIT=8, FILE=str2, STATUS='OLD', IOSTAT=i)
numlincwf = 0
DO WHILE (i == 0)
         READ (UNIT=8, FMT=*, IOSTAT=i)
         numlincwf = numlincwf + 1
END DO
numlincwf = numlincwf - 1 - 3
REWIND (UNIT=8)
ALLOCATE (cwfdat1(8,numlincwf))
ALLOCATE (cwfdat2(5,numlincwf))
DO i = 1, 3, 1
   READ (UNIT=8, FMT=*)
END DO
DO i = 1, numlincwf, 1
   READ (UNIT=8, FMT=*) cwfdat1(:,i), cwfdat2(1:2,i)
END DO
CLOSE (UNIT=8)
!
!Parameterizing the CWF Hamiltonian and obtain the eigen value
!Setting up all parameters used by ZHEEV subroutine
lda = hamiltoniansize
ALLOCATE (val(hamiltoniansize))
ALLOCATE (work(2*hamiltoniansize-1))
lwork = 2*hamiltoniansize-1
ALLOCATE (rwork(3*hamiltoniansize-2))
ALLOCATE (hamiltonian(hamiltoniansize,hamiltoniansize))
ALLOCATE (eigenvalue(hamiltoniansize,numkpoint))
DO i = 1, numlincwf, 1
   cwfdat2(3,i) = reallaticeconstant(1,1)*cwfdat1(4,i)+reallaticeconstant(1,2)*cwfdat1(5,i)+reallaticeconstant(1,3)*cwfdat1(6,i)
   cwfdat2(4,i) = reallaticeconstant(2,1)*cwfdat1(4,i)+reallaticeconstant(2,2)*cwfdat1(5,i)+reallaticeconstant(2,3)*cwfdat1(6,i)
   cwfdat2(5,i) = reallaticeconstant(3,1)*cwfdat1(4,i)+reallaticeconstant(3,2)*cwfdat1(5,i)+reallaticeconstant(3,3)*cwfdat1(6,i)
END DO
DO i = 1, numkpoint, 1
   hamiltonian = CMPLX(0.0, 0.0, KIND=dp)
   DO j = 1, numlincwf, 1
      matrixindex(1) = (cwfdat1(2,j)-1)*4+cwfdat1(7,j)+1
      matrixindex(2) = (cwfdat1(3,j)-1)*4+cwfdat1(8,j)+1
      hamiltonian(matrixindex(1),matrixindex(2)) = hamiltonian(matrixindex(1),matrixindex(2))+cwfdat2(2,j)&
                                                   *EXP(CMPLX(0.0,1.0,KIND=dp)*(kpoint(1,i)*cwfdat2(3,j)&
                                                   +kpoint(2,i)*cwfdat2(4,j)+kpoint(3,i)*cwfdat2(5,j)))
   END DO
   CALL ZHEEV('V','U',hamiltoniansize,hamiltonian,lda,val,work,lwork,rwork,info)
   eigenvalue(:,i) = val
END DO
ALLOCATE (inter(numkpoint))
inter(1) = 0.0
DO i = 2, numkpoint, 1
   inter(i) = inter(i-1)+DSQRT((kpoint(1,i)-kpoint(1,i-1))**2+(kpoint(2,i)-kpoint(2,i-1))**2+(kpoint(3,i)-kpoint(3,i-1))**2)
END DO
OPEN (UNIT=9, FILE='CWF_band.dat', STATUS='UNKNOWN')
DO i = 1, hamiltoniansize, 1
   DO j = 1, numkpoint, 1
      WRITE (UNIT=9, FMT='(F15.8,3X,F15.8)') inter(j), eigenvalue(i,j)/27.211386246
   END DO
   WRITE (UNIT=9, FMT=*)
END DO
!
CLOSE (UNIT=9)

DEALLOCATE (kpoint)
DEALLOCATE (inter)
DEALLOCATE (hamiltonian)
DEALLOCATE (cwfdat1)
DEALLOCATE (cwfdat2)
DEALLOCATE (val)
DEALLOCATE (rwork)
DEALLOCATE (work)
DEALLOCATE (eigenvalue)

STOP
END PROGRAM CWFEXTRACTION
