# =====================================================================
# COMPILER AND FLAGS
# =====================================================================
FC = /usr/lib64/openmpi/bin/mpif90
F90 = $(FC) -cpp -lm -llapack64 -fPIC -frecursive -m64 -g -fallow-argument-mismatch -fallow-invalid-boz -Wall -fdefault-integer-8 #-std=f2008ts -fall-intrinsics
OPT = -fopenmp -ffree-line-length-none -Iobj -fdefault-integer-8 -O0 -g -fbacktrace #-ffpe-trap=invalid,zero,overflow # -O3
LIB = -lm -llapack64 -lblas64 -lopenblas64 

# =====================================================================
# SOURCE REGISTRY
# =====================================================================
# Hard core modules that MUST be compiled sequentially first
CORE_F90 = module.F90 geom.F90 

# Standard standalone F90 source files (Teased apart completely from CORE)
# NOTE: ddcosmo.F90 has been completely stripped out of this array to prevent the build race condition
# mod_smash_ddpcm_oop.F90 ddcosmo.F90
SRC_F90 = main.F90 cosmo.F90 efld.F90 forces_dd.F90 mainddpcm.F90 \
	jacobi_diis.F90 matvec.F90 mkrhs.F90 basis.F90 guess.F90 \
	fileio.F90 int1.F90 machine.F90 math.F90  \
	memory.F90 scf.F90 scflib.F90 int2.F90 int2elec.F90 int2sp.F90 int2spd1.F90 \
	int2spd2.F90 int2spd3.F90 int2spd4.F90 gradient.F90 rysquad.F90 \
	dft.F90 dftfunc.F90 lebedev.F90 mp2.F90 mp2grad.F90 grad1.F90 grad2.F90 ecp.F90 \
	ecpfunc.F90 ecpder.F90 parallel.F90 setdefault.F90 setelectron.F90 \
	setparallel.F90 setdetails.F90 calcrenergy.F90 calcuenergy.F90 setdefault1.F90 \
	calcrgradient.F90 calcugradient.F90 calcrgeometry.F90 calcugeometry.F90 \
	setnextopt.F90 setdft.F90 setmp2.F90 tstamp.F90 parallelinfo.F90 para_waitall.F90 \
	para_irecvr.F90 para_isendr.F90 para_init.F90 para_sendrecvr.F90 \
	para_allgathervr.F90 para_allreducei.F90 para_allreducer.F90 calcbmatrix.F90 \
	readbasis.F90 calcnewcoordred.F90 calcnewcoord.F90 fixdtor.F90 writegeom.F90 \
	writebasis.F90 writeecp.F90 fullmtrx.F90 hessianbfgsred.F90 udftfockeri.F90 \
	hessianbfgs.F90 distarray.F90 expand.F90 ugmneri.F90 calcqcugmn.F90 \
	uhfqc.F90 setcharge.F90 rhfqc.F90 calcqcurmn.F90 gradoneei.F90 \
	calcuewdmtrx.F90 calcdkinetic.F90 calcewdmtrx.F90 calchelfey.F90 \
	calcdoverlap.F90 dghquad.F90 int1grys.F90 int1gcdd.F90 int1gcdp.F90 \
	int1gcds.F90 int1gcpp.F90 int1gcps.F90 

SRC_F77 = llgnew.f

# Heavy mathematical template tables
MOD = modulefmt.F90 modulerys.F90

# =====================================================================
# OBJECTS MAPPING
# =====================================================================
OBJ_CORE = $(addprefix obj/,$(CORE_F90:.F90=.o))
OBJ_F90  = $(addprefix obj/,$(SRC_F90:.F90=.o))
OBJ_F77  = $(addprefix obj/,$(SRC_F77:.f=.o))
OBJM     = $(addprefix obj/,$(MOD:.F90=.o))

# The master object sequence array enforces CORE maps to execute early
# We explicitly append obj/ddcosmo.o here so it links, but doesn't get compiled via SRC_F90 loops
OBJS     = $(OBJ_CORE) $(OBJM) $(OBJ_F90) $(OBJ_F77) obj/ddcosmo.o obj/mod_smash_ddpcm_oop.o
OBJDIR   = obj

.SUFFIXES:
.SUFFIXES: .F .F90 .f .o

# =====================================================================
# BUILD TARGETS
# =====================================================================
smashpcm : compile_core
	$(MAKE) $(OBJS)
	$(F90) -o bin/smashpcm $(OPT) $(OBJS) $(LIB)

smashpcm.a : compile_core
	$(MAKE) $(OBJS)
	ar rv obj/smashpcm.a $(OBJS)

# Explicit early bootstrap target rule (Now strictly handles sequential base modules into obj/)
compile_core:
	@mkdir -p $(OBJDIR) bin
	$(F90) $(OPT) -I$(OBJDIR) -J$(OBJDIR) -o obj/module.o -c src/module.F90
	$(F90) $(OPT) -I$(OBJDIR) -J$(OBJDIR) -o obj/geom.o -c src/geom.F90
	$(F90) $(OPT) -I$(OBJDIR) -J$(OBJDIR) -o obj/ddcosmo.o -c src/ddcosmo.F90
	
# Custom target rules utilizing exact literal paths to force gfortran flag overrides
obj/mod_smash_ddpcm_oop.o: src/mod_smash_ddpcm_oop.F90 obj/ddcosmo.o
	$(F90) $(OPT) -Iobj -Jobj -o obj/mod_smash_ddpcm_oop.o -c src/mod_smash_ddpcm_oop.F90

obj/scf.o: src/scf.F90 obj/mod_smash_ddpcm_oop.o
	$(F90) $(OPT) -Iobj -Jobj -o obj/scf.o -c src/scf.F90


# =====================================================================
# GENERIC PATTERN RULES (Catch-all for standard registry files)
# =====================================================================
$(OBJDIR)/%.o : src/%.F90
	$(F90) $(OPT) -J$(OBJDIR) -o $@ -c $<

$(OBJDIR)/%.o : src/%.f
	$(F90) $(OPT) -o $@ -c $<

# =====================================================================
# CLEANING
# =====================================================================
clean :
	rm -f $(OBJDIR)/*.mod $(OBJDIR)/*.o bin/smash* molden.xyz input.dat* *.out

