# ABOUTME: T2's library mode: an Impl class (a container's metaclass) lowers alone, with no program,
# ABOUTME: into functions named by its subs, for chalk's runtime -- compiled once, not linked per program.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;
use Chalk::Sereal::Decoder;
use Chalk::IR::Serialize::JSON;
use Chalk::Target::LLVM::Lower;
use Chalk::Target::LLVM::Runtime;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

sub mop_of ($class) {
    ( my $file = "lib/$class.pm" ) =~ s{::}{/}g;
    my $bytes = qx($^X -I$SON -Ilib -MO=-q,SoN,sereal,package=$class $file 2>/dev/null);
    my $graphs = Chalk::IR::Serialize::JSON::from_json( Chalk::Sereal::Decoder->new->decode($bytes) );
    return ( values %$graphs )[0]->mop;
}

my $mop = mop_of('Chalk::Impl::PROCESS_ID');
my $ll = Chalk::Target::LLVM::Lower->lower_library( mop => $mop, class => 'Chalk::Impl::PROCESS_ID' );
ok( defined $ll, 'Chalk::Impl::PROCESS_ID lowers alone' ) or diag( $Chalk::Target::LLVM::Lower::PATH->{why} // '' );
$ll //= '';
like( $ll, qr/^define \S+ %Slot \@f_Chalk_Impl_PROCESS_ID_FETCH\(/m, '...its FETCH a function named by the sub' );
like( $ll, qr/^define \S+ %Slot \@f_Chalk_Impl_PROCESS_ID_STORE\(/m, '...its STORE' );
like( $ll, qr/^define \S+ %Slot \@f_Chalk_Impl_PROCESS_ID_new\(/m, '...its constructor' );
unlike( $ll, qr/\@main\b/, '...and no program: no main' );
unlike( $ll, qr/^\@s\d+ =/m, '...its strings its own, not named as a program\'s are' );

# (it assembles with the runtime it calls into, and the one thing a program
# gives that runtime: its symbol table's start-up)
my ( $fh, $path ) = Chalk::Test::Temp->file('.ll');
print $fh Chalk::Target::LLVM::Runtime::prelude(), "\n", $ll, "\ndefine internal void \@t2_symtab_init() {\n  ret void\n}\n";
close $fh;
my $err = qx(llvm-as -o /dev/null $path 2>&1);
is( $?, 0, '...and assembles with the runtime' ) or diag($err);

# ITS ROOTS: what the runtime calls (the container protocol, a class's own
# entry points) and the subs of its class those call -- never the rest.
# (Chalk::MOP::Class, a stash's metaobject: declare_symbols, not declare_adjust.)
my $cmop = mop_of('Chalk::MOP::Class');
my $cll = Chalk::Target::LLVM::Lower->lower_library( mop => $cmop, class => 'Chalk::MOP::Class', roots => [qw(new declare_symbols)] );
ok( defined $cll, 'Chalk::MOP::Class lowers alone from its roots' ) or diag( $Chalk::Target::LLVM::Lower::PATH->{why} // '' );
$cll //= '';
like( $cll, qr/^define \S+ %Slot \@f_Chalk_MOP_Class_declare_symbols\(/m, '...a root a function' );
unlike( $cll, qr/\@f_Chalk_MOP_Class_declare_adjust\b/, '...a sub no root reaches none' );

# A CLASS THE MOP DOES NOT HOLD is refused by name.
is( Chalk::Target::LLVM::Lower->lower_library( mop => $mop, class => 'Chalk::Impl::NOSUCH' ), undef, 'a class the MOP lacks: refused' );
like( $Chalk::Target::LLVM::Lower::PATH->{why}, qr/Chalk::Impl::NOSUCH/, '...by its name' );

done_testing;
