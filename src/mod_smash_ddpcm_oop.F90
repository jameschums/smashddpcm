module mod_smash_ddpcm_oop
  implicit none
  private

  ! Publicly expose our class and the radius utility
  public :: solvationengine
  public :: assign_vdw_radii

  type :: solvationengine
     private
     logical :: is_active = .false.
     integer :: num_atoms = 0
   contains
     procedure :: init     => initialize_solvation
     procedure :: clean    => terminate_solvation
  end type solvationengine

contains    

  subroutine initialize_solvation(this, natoms, charges, coords, radii)
    class(solvationengine), intent(inout) :: this
    integer, intent(in)                   :: natoms
    real(8), intent(in)                   :: charges(:)
    real(8), intent(in)                   :: coords(:,:)
    real(8), intent(in)                   :: radii(:)

    this%num_atoms = natoms
    this%is_active = .true.
    print *, "--> [ddpcm object] Solvation tracking engine ready."
  end subroutine initialize_solvation
  
  subroutine assign_vdw_radii(natom, atomic_numbers, radii_out)
    integer, intent(in)  :: natom
    real(8), intent(in)  :: atomic_numbers(:)
    real(8), intent(out) :: radii_out(:)
    integer              :: i
    integer              :: z_num

    do i = 1, natom
       ! Round the float znuc value to an integer element identity
       z_num = nint(atomic_numbers(i))
       
       select case(z_num)
       case(1)  ! H
          radii_out(i) = 1.20d0 * 1.889726d0 
       case(2)  ! HE
          radii_out(i) = 1.40d0 * 1.889726d0
       case(3)  ! LI
          radii_out(i) = 1.82d0 * 1.889726d0
       case(4)  ! BE
          radii_out(i) = 1.53d0 * 1.889726d0
       case(5)  ! B
          radii_out(i) = 1.92d0 * 1.889726d0
       case(6)  ! C
          radii_out(i) = 1.70d0 * 1.889726d0 ! 3.212 Bohr
       case(7)  ! N
          radii_out(i) = 1.55d0 * 1.889726d0
       case(8)  ! O
          radii_out(i) = 1.52d0 * 1.889726d0 ! 2.872 Bohr
       case(9)  ! F
          radii_out(i) = 1.47d0 * 1.889726d0
       case(10) ! NE
          radii_out(i) = 1.54d0 * 1.889726d0
       case(11) ! NA
          radii_out(i) = 2.27d0 * 1.889726d0
       case(12) ! MG
          radii_out(i) = 1.73d0 * 1.889726d0
       case(13) ! AL
          radii_out(i) = 1.84d0 * 1.889726d0
       case(14) ! SI
          radii_out(i) = 2.10d0 * 1.889726d0
       case(15) ! P
          radii_out(i) = 1.80d0 * 1.889726d0
       case(16) ! S
          radii_out(i) = 1.80d0 * 1.889726d0
       case(17) ! CL
          radii_out(i) = 1.75d0 * 1.889726d0
       case(18) ! AR
          radii_out(i) = 1.88d0 * 1.889726d0
       case(35) ! BR
          radii_out(i) = 3.50d0              ! Explicit Bromine in Bohr
       case default
          ! fallback default value for unlisted heavier elements (in Bohr)
          radii_out(i) = 2.00d0 * 1.889726d0 
       end select
    end do
  end subroutine assign_vdw_radii

  subroutine terminate_solvation(this)
    class(solvationengine), intent(inout) :: this
    this%is_active = .false.
  end subroutine terminate_solvation

end module mod_smash_ddpcm_oop

