SUBROUTINE DOTPRODUCT(vector1,vector2,volume)

IMPLICIT NONE

INTEGER, PARAMETER             :: dp = SELECTED_REAL_KIND(15,14)    !Accuracy for the floating variable
REAL (KIND=dp)                 :: vector1(3), vector2(3), volume    !Variables between main and subroutine codes

volume = DOT_PRODUCT(vector1,vector2)

RETURN
END SUBROUTINE DOTPRODUCT

SUBROUTINE CROSSPRODUCT(vector1,vector2,result)

IMPLICIT NONE

INTEGER, PARAMETER             :: dp = SELECTED_REAL_KIND(15,14)    !Accuracy for the floating variable
REAL (KIND=dp)                 :: vector1(3), vector2(3), result(3) !Variables between main and subroutine codes

result(1) = vector1(2)*vector2(3)-vector1(3)*vector2(2)
result(2) = vector1(3)*vector2(1)-vector1(1)*vector2(3)
result(3) = vector1(1)*vector2(2)-vector1(2)*vector2(1)

RETURN
END SUBROUTINE CROSSPRODUCT

SUBROUTINE KSPACE(latticeinrealspace,latticeinkspace)

IMPLICIT NONE

INTEGER, PARAMETER             :: dp = SELECTED_REAL_KIND(15,14) !Accuracy for the floating variable
REAL (KIND=dp)                 :: latticeinrealspace(3,3)  !Lattice constant for unit cell in the real space
REAL (KIND=dp)                 :: latticeinkspace(3,3)     !Lattice constant for unit cell in the reciprocal space
REAL (KIND=dp)                 :: volume                   !Volume or area or length of the unit cell in the real space
REAL (KIND=dp)                 :: cross(3)                 !Cross product of two vectors
REAL (KIND=dp)                 :: pi                       !Constant pi

pi = DACOS(-1.0d0)

CALL CROSSPRODUCT(latticeinrealspace(:,2),latticeinrealspace(:,3),cross)
CALL DOTPRODUCT(latticeinrealspace(:,1),cross,volume)

latticeinkspace(:,1) = cross / volume
CALL CROSSPRODUCT(latticeinrealspace(:,3),latticeinrealspace(:,1),cross)
latticeinkspace(:,2) = cross / volume
CALL CROSSPRODUCT(latticeinrealspace(:,1),latticeinrealspace(:,2),cross)
latticeinkspace(:,3) = cross / volume

latticeinkspace = latticeinkspace * 2.0d0 * pi

RETURN
END SUBROUTINE KSPACE

MODULE GEOMETRY

IMPLICIT NONE

INTEGER, PARAMETER             :: dp = SELECTED_REAL_KIND(15,14) !Accuracy for the floating variable

TYPE :: neighbour
     INTEGER                   :: atomi                    !Coordinate of Atom i
     INTEGER                   :: atomj                    !Coordinate of Atom j
     REAL (KIND=dp)            :: rvector(3)               !Vector pointing from atom i to atom j
     REAL (KIND=dp)            :: region                   !Distance between each atom pair
END TYPE neighbour

CONTAINS
SUBROUTINE NEIGHBOURHAMILTONIAN(latticeinrealspace,atomcoordinate,natom,nbond,bondlist,distance,delta)

INTEGER                        :: i, j
REAL (KIND=dp)                 :: latticeinrealspace(3,3)  !Lattice constant for unit cell in the real space
REAL (KIND=dp)                 :: atomcoordinate(3,2)      !Coodinate of atom in the unit cell
INTEGER                        :: natom                    !Total number of atom in the unit cell
TYPE (neighbour), ALLOCATABLE  :: bondlist(:)              !Variable to store the first neighbour bonding pair
INTEGER                        :: nbond                    !Number of the first neighbour bonding pair
REAL (KIND=dp)                 :: distance                 !Distance for the first neighbour atom pair
REAL (KIND=dp)                 :: delta                    !Error interval for the distance for first atom pair
INTEGER                        :: n1, n2, n3               !Variables to compose the R vector in the real space
INTEGER                        :: bondindex                !Number counter of the first neighbour atom pair
REAL (KIND=dp)                 :: rcell(3)                 !Variable to store the R vector in the real space
REAL (KIND=dp)                 :: atomdistance             !Distance between each atom pair

IF (ALLOCATED(bondlist)) DEALLOCATE (bondlist)
ALLOCATE (bondlist(natom**2*9))

nbond = 0
bondindex = 0

DO i = 1, natom, 1
   DO j = 1, natom, 1
      DO n1 = -1, 1, 1
         DO n2 = -1, 1, 1
            DO n3 = -1, 1, 1
               rcell = n1*latticeinrealspace(:,1)+n2*latticeinrealspace(:,2)+n3*latticeinrealspace(:,3)
               atomdistance = DSQRT(SUM((atomcoordinate(:,i)-atomcoordinate(:,j)+rcell)**2))
               IF ((atomdistance >= distance-delta) .AND. (atomdistance <= distance+delta)) THEN
                  bondindex = bondindex+1
                  bondlist(bondindex)%atomi = i
                  bondlist(bondindex)%atomj = j
                  bondlist(bondindex)%region = atomdistance
                  bondlist(bondindex)%rvector = atomcoordinate(:,i)-atomcoordinate(:,j)+rcell
               END IF
            END DO
         END DO
      END DO
   END DO
END DO

nbond = bondindex

BLOCK
   TYPE (neighbour), ALLOCATABLE :: templist(:)
   ALLOCATE (templist(nbond))
   templist = bondlist(1:nbond)
   CALL MOVE_ALLOC(FROM=templist, TO=bondlist)
END BLOCK

RETURN
END SUBROUTINE NEIGHBOURHAMILTONIAN

END MODULE GEOMETRY

MODULE PROPERTY
!'vxelement' and 'vyelement' matrice method is much more faster than 'vxjk' and 'vyjk' method
CONTAINS

SUBROUTINE CONDUCTIVITYKUBOGREENWOOD(kcoordinate,nfirstbond,firstlist,natom,onsite,hopping,&
                                     energyrange,numenergypoint,broadening,energy_comm,&
                                     conkubogreenwood)

USE GEOMETRY
USE mpi

IMPLICIT NONE

INTEGER                        :: i, j, k
REAL (KIND=dp)                 :: kcoordinate(3)           !Coordinate of k point
INTEGER                        :: natom                    !Total number of atom in the unit cell
REAL (KIND=dp), ALLOCATABLE    :: onsite(:)                !Variable to store the onsite energy
REAL (KIND=dp)                 :: hopping                  !Hopping value with Unit of eV
REAL (KIND=dp)                 :: energyrange(2)           !Energy range for Kubo Greenwood method
INTEGER                        :: numenergypoint           !Number of energy point for Kubo Greenwood method
REAL (KIND=dp)                 :: broadening               !Broadening value for Kubo Greenwood method
INTEGER                        :: energy_comm              !Communicator for the energy process group
COMPLEX (KIND=dp), ALLOCATABLE :: conkubogreenwood(:,:)    !Charge conductivity at different energy point
COMPLEX (KIND=dp), ALLOCATABLE :: local_conkubogreenwood(:,:) !Energy-point result on one process
INTEGER                        :: energy_rank              !Rank in the energy process group
INTEGER                        :: energy_size              !Size of the energy process group
INTEGER                        :: ierr                     !MPI error code
TYPE (neighbour), ALLOCATABLE  :: firstlist(:)             !Variable to store the first neighbour bonding pair
INTEGER                        :: nfirstbond               !Number of the first neighbour bonding pair
COMPLEX (KIND=dp)              :: phasefactor              !Phase factor in the Hamiltonian
COMPLEX (KIND=dp), ALLOCATABLE :: honsite(:,:)             !Matrix to store the onsite energy term
COMPLEX (KIND=dp), ALLOCATABLE :: hhopping(:,:)            !Matrix to store the first neighbour hopping term
COMPLEX (KIND=dp), ALLOCATABLE :: hamiltonian(:,:)         !Matrix to store the whole hamiltonian
COMPLEX (KIND=dp), ALLOCATABLE :: velocityx(:,:)           !Matrix to sotre the velocity along x axis
COMPLEX (KIND=dp), ALLOCATABLE :: velocityy(:,:)           !Matrix to sotre the velocity along y axis
REAL (KIND=dp)                 :: energypoint              !Energy point
REAL (KIND=dp)                 :: phase                    !Dot product between k in real and R in reciprocal spaces
!COMPLEX (KIND=dp)              :: vxjk                     !Expectation value of velocity operator along x axis
!COMPLEX (KIND=dp)              :: vyjk                     !Expectation value of velocity operator along y axis
COMPLEX (KIND=dp)              :: grgaj                    !<j|G^R-G^A|j>
COMPLEX (KIND=dp)              :: grgak                    !<k|G^R-G^A|k>
COMPLEX (KIND=dp), ALLOCATABLE :: vxelement(:,:)           !Matrix to sotre the velocity along x axis
COMPLEX (KIND=dp), ALLOCATABLE :: vyelement(:,:)           !Matrix to sotre the velocity along y axis

REAL (KIND=dp), ALLOCATABLE    :: eigenvalue(:)            !Eigenvalue
INTEGER                        :: info                     !ZHEEV Variable
REAL (KIND=dp), ALLOCATABLE    :: rwork(:)                 !ZHEEV Variable
COMPLEX (KIND=dp), ALLOCATABLE :: work(:)                  !ZHEEV Variable
INTEGER                        :: lwork                    !ZHEEV Variable

!Parameterizeing and diagonalising the Hamiltonian
ALLOCATE (honsite(natom,natom))
ALLOCATE (hhopping(natom,natom))
ALLOCATE (hamiltonian(natom,natom))
honsite = CMPLX(0.0, 0.0, KIND=dp)
DO i = 1, natom, 1
   honsite(i,i) = CMPLX(onsite(i), 0.0, KIND=dp)
END DO
ALLOCATE (rwork(MAX(1,3*natom-2)))
lwork = MAX(1,3*natom-1)
ALLOCATE (work(lwork))
ALLOCATE (eigenvalue(natom))
ALLOCATE (velocityx(natom,natom))
ALLOCATE (velocityy(natom,natom))
ALLOCATE (local_conkubogreenwood(2,numenergypoint))
conkubogreenwood = CMPLX(0.0d0, 0.0d0, KIND=dp)
local_conkubogreenwood = CMPLX(0.0d0, 0.0d0, KIND=dp)
hhopping = CMPLX(0.0, 0.0, KIND=dp)
velocityx = CMPLX(0.0, 0.0, KIND=dp)
velocityy = CMPLX(0.0, 0.0, KIND=dp)
DO i = 1, nfirstbond, 1
   IF (firstlist(i)%atomi > firstlist(i)%atomj) CYCLE
   phase = DOT_PRODUCT(kcoordinate,firstlist(i)%rvector)
   phasefactor = CMPLX(COS(phase), SIN(phase), KIND=dp)
   hhopping(firstlist(i)%atomi,firstlist(i)%atomj) = hhopping(firstlist(i)%atomi,firstlist(i)%atomj)+hopping*phasefactor
   phasefactor = CMPLX(COS(phase), SIN(phase), KIND=dp)*CMPLX(0.0, 1.0, KIND=dp)*firstlist(i)%rvector(1)
   velocityx(firstlist(i)%atomi,firstlist(i)%atomj) = velocityx(firstlist(i)%atomi,firstlist(i)%atomj)+hopping*phasefactor
   velocityx(firstlist(i)%atomj,firstlist(i)%atomi) = CONJG(velocityx(firstlist(i)%atomi,firstlist(i)%atomj))
   phasefactor = CMPLX(COS(phase), SIN(phase), KIND=dp)*CMPLX(0.0, 1.0, KIND=dp)*firstlist(i)%rvector(2)
   velocityy(firstlist(i)%atomi,firstlist(i)%atomj) = velocityy(firstlist(i)%atomi,firstlist(i)%atomj)+hopping*phasefactor
   velocityy(firstlist(i)%atomj,firstlist(i)%atomi) = CONJG(velocityy(firstlist(i)%atomi,firstlist(i)%atomj))
END DO
hamiltonian = honsite + hhopping
CALL ZHEEV('V','U',natom,hamiltonian,natom,eigenvalue,work,lwork,rwork,info)
ALLOCATE (vxelement(natom,natom))
ALLOCATE (vyelement(natom,natom))
vxelement = MATMUL(CONJG(TRANSPOSE(hamiltonian)),MATMUL(velocityx, hamiltonian))
vyelement = MATMUL(CONJG(TRANSPOSE(hamiltonian)),MATMUL(velocityy, hamiltonian))
CALL MPI_COMM_RANK(energy_comm,energy_rank,ierr)
CALL MPI_COMM_SIZE(energy_comm,energy_size,ierr)
DO i = energy_rank+1, numenergypoint, energy_size
   energypoint = energyrange(1)+(energyrange(2)-energyrange(1))/DBLE(numenergypoint)*DBLE(i-1)
   DO j = 1, natom, 1
      DO k = 1, natom, 1
!         vxjk = DOT_PRODUCT(hamiltonian(:,j),MATMUL(velocityx,hamiltonian(:,k)))
!         vyjk = DOT_PRODUCT(hamiltonian(:,j),MATMUL(velocityy,hamiltonian(:,k)))
         grgaj = 1.0d0/(energypoint-eigenvalue(j)+CMPLX(0.0, 1.0, KIND=dp)*broadening)&
                 -1.0d0/(energypoint-eigenvalue(j)-CMPLX(0.0, 1.0, KIND=dp)*broadening)
         grgak = 1.0d0/(energypoint-eigenvalue(k)+CMPLX(0.0, 1.0, KIND=dp)*broadening)&
                 -1.0d0/(energypoint-eigenvalue(k)-CMPLX(0.0, 1.0, KIND=dp)*broadening)
!         conkubogreenwood(1,i)=conkubogreenwood(1,i)+vxjk*grgak*CONJG(vxjk)*grgaj
!         conkubogreenwood(2,i)=conkubogreenwood(2,i)+vyjk*grgak*CONJG(vyjk)*grgaj
         local_conkubogreenwood(1,i)=local_conkubogreenwood(1,i)+vxelement(j,k)*grgak*vxelement(k,j)*grgaj
         local_conkubogreenwood(2,i)=local_conkubogreenwood(2,i)+vyelement(j,k)*grgak*vyelement(k,j)*grgaj
      END DO
   END DO
END DO

! Only the energy-group root receives the complete result. Other ranks keep zero.
CALL MPI_REDUCE(local_conkubogreenwood,conkubogreenwood,2*numenergypoint,&
                MPI_DOUBLE_COMPLEX,MPI_SUM,0,energy_comm,ierr)
!

DEALLOCATE (honsite)
DEALLOCATE (hhopping)
DEALLOCATE (hamiltonian)
DEALLOCATE (eigenvalue)
DEALLOCATE (velocityx)
DEALLOCATE (velocityy)
DEALLOCATE (local_conkubogreenwood)
DEALLOCATE (vxelement)
DEALLOCATE (vyelement)
DEALLOCATE (rwork)
DEALLOCATE (work)

RETURN
END SUBROUTINE CONDUCTIVITYKUBOGREENWOOD

END MODULE PROPERTY

PROGRAM TIGHTBINDINGFORGRAPHENE

USE GEOMETRY

USE PROPERTY

USE MPI

IMPLICIT NONE

INTEGER                        :: i, j, k, l
CHARACTER (LEN=100)            :: str                      !Variable to store data from 'Graphene.vasp' file
REAL (KIND=dp)                 :: inter(5)                 !Variable for DOS calculation
REAL (KIND=dp)                 :: scalingfactor            !Scaling factor in 'Graphene.vasp' file
REAL (KIND=dp)                 :: latticeinrealspace(3,3)  !Lattice constant for unit cell in the real space
REAL (KIND=dp)                 :: latticeinkspace(3,3)     !Lattice constant for unit cell in the reciprocal space
INTEGER                        :: natom                    !Total number of atom in the unit cell
REAL (KIND=dp), ALLOCATABLE    :: onsite(:)                !Variable to store the onsite energy
REAL (KIND=dp)                 :: hopping                  !Hopping value with Unit of eV
INTEGER                        :: kmesh(2)                 !k point mesh for Kubo Greenwood method
REAL (KIND=dp)                 :: energyrange(2)           !Energy range for Kubo Greenwood method
REAL (KIND=dp), ALLOCATABLE    :: kpoint(:,:)              !Coordinate k point for Kubo Greenwood method
INTEGER                        :: numenergypoint           !Number of energy point for Kubo Greenwood method
REAL (KIND=dp)                 :: broadening               !Broadening value for Kubo Greenwood method
REAL (KIND=dp)                 :: factor                   !Coefficient for the DOS with 2D Tetrahedron method
INTEGER                        :: kindex(3)                !k index for the triangle
REAL (KIND=dp)                 :: atomcoordinate(3,2)      !Coodinate of atom in the unit cell
REAL (KIND=dp)                 :: pi                       !Constant pi
REAL (KIND=dp)                 :: habr                     !Constant hbar (Unit: eV*s)
REAL (KIND=dp)                 :: area                     !Area of graphene sheet (Uunit: Angstrom^2)
REAL (KIND=dp)                 :: firstneighbour           !Distance for the first neighbour atom pair
TYPE (neighbour), ALLOCATABLE  :: firstlist(:)             !Variable to store the first neighbour bonding pair
INTEGER                        :: nfirstbond               !Number of the first neighbour bonding pair
REAL (KIND=dp)                 :: delta                    !Error interval for the distance for first atom pair
COMPLEX (KIND=dp), ALLOCATABLE :: conkubogreenwood(:,:)    !Charge conductivity at different energy point and a single k point
COMPLEX (KIND=dp), ALLOCATABLE :: conductivity(:,:)        !Local conductivity summed over assigned k points
COMPLEX (KIND=dp), ALLOCATABLE :: conductivity_result(:,:) !Global conductivity collected on rank 0
INTEGER                        :: timer(2)                 !Time counter
INTEGER                        :: timerate                 !Rate of timer
INTEGER                        :: ierr                     !MPI error code
INTEGER                        :: rank                     !Rank in MPI_COMM_WORLD
INTEGER                        :: numproc                  !Number of MPI processes
INTEGER                        :: kgroup                   !k-point process-group index
INTEGER                        :: numkgroup                !Number of k-point process groups
INTEGER                        :: energygroup              !Energy-loop process-group index
INTEGER                        :: numenergygroup           !Processes in each energy-loop group
INTEGER                        :: energy_comm              !Communicator for one energy process group
INTEGER                        :: energy_rank              !Rank in the energy process group
INTEGER                        :: energy_size              !Size of the energy process group
INTEGER                        :: divisor                  !Temporary divisor for process-grid setup
INTEGER                        :: divisor_limit            !Temporary divisor limit

CALL MPI_INIT(ierr)
CALL MPI_COMM_RANK(MPI_COMM_WORLD,rank,ierr)
CALL MPI_COMM_SIZE(MPI_COMM_WORLD,numproc,ierr)

! Split the processes into numkgroup x numenergygroup groups. The outer k loop
! is distributed over k groups; the inner energy loop is distributed inside
! each group. For four MPI ranks, the default split is 2 by 2
numenergygroup = 1
divisor_limit = INT(SQRT(DBLE(numproc)))
DO divisor = 1, divisor_limit, 1
   IF (MOD(numproc,divisor) == 0) numenergygroup = divisor
END DO
numkgroup = numproc/numenergygroup
kgroup = rank/numenergygroup
energygroup = MOD(rank,numenergygroup)

CALL MPI_COMM_SPLIT(MPI_COMM_WORLD,kgroup,energygroup,energy_comm,ierr)
CALL MPI_COMM_RANK(energy_comm,energy_rank,ierr)
CALL MPI_COMM_SIZE(energy_comm,energy_size,ierr)

IF (rank == 0) THEN
   WRITE (*,'(A,I0,A,I0,A,I0,A)') 'MPI process grid: ',numkgroup, &
         'k-point groups x ',numenergygroup,' energy processes per group'
END IF

CALL MPI_BARRIER(MPI_COMM_WORLD,ierr)
CALL SYSTEM_CLOCK(timer(1), timerate)

!Parameterization
pi = DACOS(-1.0d0)
habr = 6.582119d-16
scalingfactor = 2.46d0
latticeinrealspace = 0.0d0
latticeinrealspace(1,1) = 1.0d0*scalingfactor
latticeinrealspace(1,2) = 1.0d0*scalingfactor*DCOS(2.0d0*pi/3.0d0)
latticeinrealspace(2,2) = 1.0d0*scalingfactor*DSIN(2.0d0*pi/3.0d0)
latticeinrealspace(3,3) = 1.0d0*scalingfactor
area = DOT_PRODUCT(latticeinrealspace(:,1),latticeinrealspace(:,2))
firstneighbour = 1.42d0
delta = 1.0d-1
natom = 2
atomcoordinate = 0.0d0
atomcoordinate(1,1) = 2.0d0*latticeinrealspace(1,1)/3.0d0+1.0d0*latticeinrealspace(1,2)/3.0d0+0.0d0*latticeinrealspace(1,3)
atomcoordinate(2,1) = 2.0d0*latticeinrealspace(2,1)/3.0d0+1.0d0*latticeinrealspace(2,2)/3.0d0+0.0d0*latticeinrealspace(2,3)
atomcoordinate(3,1) = 2.0d0*latticeinrealspace(3,1)/3.0d0+1.0d0*latticeinrealspace(3,2)/3.0d0+0.0d0*latticeinrealspace(3,3)
atomcoordinate(1,2) = 1.0d0*latticeinrealspace(1,1)/3.0d0+2.0d0*latticeinrealspace(1,2)/3.0d0+0.0d0*latticeinrealspace(1,3)
atomcoordinate(2,2) = 1.0d0*latticeinrealspace(2,1)/3.0d0+2.0d0*latticeinrealspace(2,2)/3.0d0+0.0d0*latticeinrealspace(2,3)
atomcoordinate(3,2) = 1.0d0*latticeinrealspace(3,1)/3.0d0+2.0d0*latticeinrealspace(3,2)/3.0d0+0.0d0*latticeinrealspace(3,3)
hopping = -2.7d0
!

IF (rank == 0) THEN
   OPEN (UNIT=3, FILE='Graphene.vasp', STATUS='OLD', IOSTAT=k)
   IF (k /= 0) THEN
      WRITE (*,'(A)') 'Error: cannot open Graphene.vasp.'
      CALL MPI_ABORT(MPI_COMM_WORLD,1,ierr)
   END IF
END IF

!Calculating the lattice vector of unit cell in the reciprocal space
CALL KSPACE(latticeinrealspace,latticeinkspace)
!

!Obtaining the first neighbour bonding list
CALL NEIGHBOURHAMILTONIAN(latticeinrealspace,atomcoordinate,natom,nfirstbond,firstlist,firstneighbour,delta)
!

!Reading parameters and calculating the coordinates of k points for DOS
ALLOCATE (onsite(natom))
onsite = 0.0d0
IF (rank == 0) THEN
   DO WHILE (k == 0)
            READ (UNIT=3, FMT='(a)', IOSTAT=k) str
            str = ADJUSTL(str)
            i = INDEX(str,':')
            IF (i /= 0) THEN
               SELECT CASE(str(1:i-1))
                      CASE('onsite')
                          READ (UNIT=str(i+1:), FMT=*) onsite
                      CASE('k point mesh for Kubo Greenwood method')
                          READ (UNIT=str(i+1:), FMT=*) kmesh
                      CASE('Energy range for Kubo Greenwood method')
                          READ (UNIT=str(i+1:), FMT=*) energyrange
                      CASE('Energy point for Kubo Greenwood method')
                          READ (UNIT=str(i+1:), FMT=*) numenergypoint
                      CASE('broadening value for Kubo Greenwood method')
                          READ (UNIT=str(i+1:), FMT=*) broadening
               END SELECT
            END IF
   END DO
   CLOSE (UNIT=3)
END IF

CALL MPI_BCAST(onsite,natom,MPI_DOUBLE_PRECISION,0,MPI_COMM_WORLD,ierr)
CALL MPI_BCAST(kmesh,2,MPI_INTEGER,0,MPI_COMM_WORLD,ierr)
CALL MPI_BCAST(energyrange,2,MPI_DOUBLE_PRECISION,0,MPI_COMM_WORLD,ierr)
CALL MPI_BCAST(numenergypoint,1,MPI_INTEGER,0,MPI_COMM_WORLD,ierr)
CALL MPI_BCAST(broadening,1,MPI_DOUBLE_PRECISION,0,MPI_COMM_WORLD,ierr)
ALLOCATE (kpoint(3,kmesh(1)*kmesh(2)))
kpoint = 0.0d0
DO i = 1, kmesh(1), 1
   DO j = 1, kmesh(2), 1
      kpoint(1,(i-1)*kmesh(2)+j) = DBLE(i-1)/DBLE(kmesh(1))*latticeinkspace(1,1)+DBLE(j-1)/DBLE(kmesh(2))*latticeinkspace(1,2)
      kpoint(2,(i-1)*kmesh(2)+j) = DBLE(i-1)/DBLE(kmesh(1))*latticeinkspace(2,1)+DBLE(j-1)/DBLE(kmesh(2))*latticeinkspace(2,2)
   END DO
END DO
!

!Parameterizeing and diagonalising the Hamiltonian
ALLOCATE (conkubogreenwood(2,numenergypoint))
ALLOCATE (conductivity(2,numenergypoint))
ALLOCATE (conductivity_result(2,numenergypoint))
conductivity = CMPLX(0.0d0, 0.0d0, KIND=dp)

DO i = kgroup+1, kmesh(1)*kmesh(2), numkgroup
   CALL CONDUCTIVITYKUBOGREENWOOD(kpoint(1:3,i),nfirstbond,firstlist,natom,onsite,hopping,&
                                  energyrange,numenergypoint,broadening,energy_comm,&
                                  conkubogreenwood)
   conductivity = conductivity+conkubogreenwood
END DO

CALL MPI_REDUCE(conductivity,conductivity_result,2*numenergypoint,&
                MPI_DOUBLE_COMPLEX,MPI_SUM,0,MPI_COMM_WORLD,ierr)
!

IF (rank == 0) THEN
   conductivity_result = conductivity_result/4.0d0/pi/area
   OPEN (UNIT=4, FILE='Conductivity_along_x_axis.dat', STATUS='UNKNOWN')
   OPEN (UNIT=7, FILE='Conductivity_along_y_axis.dat', STATUS='UNKNOWN')
   OPEN (UNIT=8, FILE='Duration.dat', STATUS='UNKNOWN')
   DO i = 1, numenergypoint, 1
       WRITE (UNIT=4, FMT='(F15.8,3X,E15.8)') energyrange(1)+(energyrange(2)-energyrange(1))/DBLE(numenergypoint)*DBLE(i-1),&
                                              REAL(conductivity_result(1,i))
       WRITE (UNIT=7, FMT='(F15.8,3X,E15.8)') energyrange(1)+(energyrange(2)-energyrange(1))/DBLE(numenergypoint)*DBLE(i-1),&
                                              REAL(conductivity_result(2,i))
   END DO
END IF
!
CALL MPI_BARRIER(MPI_COMM_WORLD,ierr)
CALL SYSTEM_CLOCK(timer(2))
IF (rank == 0) THEN
   WRITE (UNIT=8, FMT='(A11,F20.8,A8)') 'Duration is',REAL(timer(2)-timer(1))/timerate, 'seconds.'
END IF

DEALLOCATE (firstlist)
DEALLOCATE (onsite)
DEALLOCATE (kpoint)
DEALLOCATE (conkubogreenwood)
DEALLOCATE (conductivity)
DEALLOCATE (conductivity_result)

IF (rank == 0) THEN
   CLOSE (UNIT=4)
   CLOSE (UNIT=7)
   CLOSE (UNIT=8)
END IF

CALL MPI_COMM_FREE(energy_comm,ierr)
CALL MPI_FINALIZE(ierr)

STOP
END PROGRAM TIGHTBINDINGFORGRAPHENE

