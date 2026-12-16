#!/bin/bash

#SBATCH --job-name=DFT          # Job name
#SBATCH --partition=cpu8358     # Partition name, Or cpu6348
#SBATCH --nodes=1               # Number of nodes
#SBATCH --ntasks-per-node=1     # One task per node
#SBATCH --cpus-per-task=1       # One thread per task
#SBATCH --qos=300cores          # Quality of Service (QOS) setting
#SBATCH --output=%j.out         # Standard output (%j will be replaced with the job ID)
#SBATCH --error=%j.error        # Standard error (%j will be replaced with the job ID)
#SBATCH --mail-type=ALL

ml purge
ml x-openmx

export OMP_NUM_THREADS=$SLURM_CPUS_PER_TASK
ulimit -s unlimited

cd $SLURM_SUBMIT_DIR

input=bulk_GaN.dat

mpirun -np $SLURM_NTASKS \
       -genv OMP_NUM_THREADS=$SLURM_CPUS_PER_TASK \
       openmx $input -nt $SLURM_CPUS_PER_TASK > output.log
