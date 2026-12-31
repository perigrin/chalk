# ABOUTME: A lexical sub that a closure calls inside another closure is called directly, as in one closure:
# ABOUTME: the cell that the outer closure hands on holds nothing, and T2 refused the program for it.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
my $LLI = Chalk::CodeGen::Harness::LLI->lli;
require Chalk::CodeGen::Harness::TapDiff;

sub same ( $name, $src ) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "use v5.42;\n$src\n";
    close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    is( $r->{verdict}, 'SAME', $name ) or diag "$r->{why}\nT2: $r->{llvm}{out}$r->{llvm}{err}\nperl: $r->{perl}{out}$r->{perl}{err}";
}

same 'called in each of three nested closures' => <<'EOP';
my sub ok ($n) { say "ok $n" }
sub run ($c) { $c->() }
run( sub { ok(1); run( sub { ok(2); run( sub { ok(3) } ) } ) } );
EOP
same 'called in the innermost only, which captures a variable too' => <<'EOP';
my $seen = 0;
my sub ok ($n) { $seen += $n; say "ok $n" }
sub run ($c) { $c->() }
run( sub { my $k = 5; run( sub { ok($k); $k++ } ); say $k } );
say $seen;
EOP
done_testing;
