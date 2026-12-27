# ABOUTME: chalk's runtime part for containers' metaclasses (Impl.ll, Impl.tsv) is committed as
# ABOUTME: tools/build-impl-runtime.pl makes it now: rebuilt here, and the same bytes, or stale.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;
use Chalk::Target::LLVM::Runtime;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

my $RT = 'lib/Chalk/Target/LLVM/Runtime';
sub slurp ($f) { open my $fh, '<:raw', $f or return undef; local $/; my $s = readline $fh; close $fh; $s }

my $dir = Chalk::Test::Temp->dir;
my $out = qx(PERL5_SON_LIB=$SON $^X -Ilib tools/build-impl-runtime.pl $dir 2>&1);
is( $?, 0, 'the runtime builds' ) or diag($out);
for my $f (qw(Impl.ll Impl.tsv)) {
    ok( defined slurp("$RT/$f") && slurp("$RT/$f") eq ( slurp("$dir/$f") // '' ),
        "the committed $f is current (else: PERL5_SON_LIB=... perl -Ilib tools/build-impl-runtime.pl)" );
}

# IT IS WHAT A PROGRAM'S RUNTIME JOINS: it assembles with the prelude (and the
# one thing a program gives it, its symbol table's start-up).
my ( $fh, $path ) = Chalk::Test::Temp->file('.ll');
print $fh Chalk::Target::LLVM::Runtime::prelude(), "\n", slurp("$RT/Impl.ll") // '', "\ndefine internal void \@t2_symtab_init() {\n  ret void\n}\n";
close $fh;
my $err = qx(llvm-as -o /dev/null $path 2>&1);
is( $?, 0, '...and assembles with the runtime' ) or diag($err);

# ITS MANIFEST names each class's functions; a class T2 refuses, by why.
my %fn = map { my @f = split /\t/; ( "$f[0] $f[1]" => $f[2] ) } split /\n/, slurp("$RT/Impl.tsv") // '';
is( $fn{'Chalk::Impl::PROCESS_ID FETCH'}, '@fi_Chalk_Impl_PROCESS_ID_FETCH', '$$\'s FETCH named' );
like( $fn{'Chalk::Impl::Array -'} // '', qr/\AREFUSED: /, 'a class T2 refuses: named so, with why' );

done_testing;
