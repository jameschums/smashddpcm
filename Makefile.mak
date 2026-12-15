#F90 = ifort -DnoMPI -fpp -fPIC -DILP64 
#LIB = -qmkl=parallel  
#OPT = -qopenmp -i8 -QxHost -ilp64 
F90 = gfortran -DnoMPI -cpp -fallow-argument-mismatch -DILP64
LIB = -lm  -L"C:\Program Files (x86)\Intel\oneAPI\mkl\2022.1.0\redist" \
	-Ilibblas.dll -Iliblapack.dll -Ilibblas.dll  -Iliblapack.lib \
	-I"C:\Program Files (x86)\Intel\oneAPI\mkl\2022.1.0\redist\intel64\mkl_rt.2.dll" \
	-L..\lapack
#-L..\..\..\..\..\msys64\mingw64\lib\ -L..\..\..\..\..\msys64\mingw64\include -L..\..\..\..\..\msys64\mingw64\bin \
#	-L"C:\Program Files (x86)\Intel\oneAPI\mkl\2022.1.0\include" -I"C:\Program Files (x86)\Intel\oneAPI\mkl\2022.1.0\bin\intel64\mkl_link_tool.exe" \
#	-L"C:\Program Files (x86)\Intel\oneAPI\mkl\2022.1.0\lib\intel64"
#-lmkl # high performance libraries are recommended -llapack -lblas  # error obj.f90
OPT = -O3 -fopenmp -fdefault-integer-8 #-ilp64
SRC =   basis.F90 geom.F90 guess.F90 fileio.F90 int1.F90 machine.F90 main.F90 math.F90 \
	memory.F90 scf.F90 scflib.F90 int2.F90 int2elec.F90 int2sp.F90 int2spd1.F90 \
	int2spd2.F90 int2spd3.F90 int2spd4.F90 gradient.F90 rysquad.F90 \
	dft.F90 dftfunc.F90 lebedev.F90 mp2.F90 mp2grad.F90 grad1.F90 grad2.F90 ecp.F90 \
	ecpfunc.F90 ecpder.F90 parallel.F90 
MOD = module.F90 modulefmt.F90 modulerys.F90
OBJ = $(addprefix obj/,$(SRC:.F90=.o))
OBJM= $(addprefix obj/,$(MOD:.F90=.o))
OBJS= $(OBJM) $(OBJ)
OBJDIR= obj
.SUFFIXES:
.SUFFIXES: .F .F90 .o

smash.exe : $(OBJS)
	$(F90) -o smash.exe -I $(OBJDIR) $(OPT) $(OBJS) $(LIB)

smash.a : $(OBJS)
	ar rv smash.a $(OBJS)

$(OBJDIR)/%.o : src/%.F90
#ifort	$(F90) $(OPT) -module $(OBJDIR) -o $@ -c $<
	$(F90) $(OPT) -J$(OBJDIR) -o $@ -c $<

$(OBJ): $(addprefix src/,$(MOD))

clean :
	del $(OBJDIR)/*.mod $(OBJDIR)/*.o bin/smash* $(OBJDIR)/*.o bin/smash* obj/*.obj obj/*.o *.mod *.o
# -I 'C:\Program Files (x86)\Intel\oneAPI\compiler\2022.1.0\windows\compiler\lib\intel64_win\'
