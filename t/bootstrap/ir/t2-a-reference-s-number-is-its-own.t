# ABOUTME: A reference taken as a number (0 + $r, int, %d, a hash's key) is that value's alone while the program runs:
# ABOUTME: no later one is at its address. (No heap check here: a checking program never uses a block again.)
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
BEGIN { delete $ENV{CHALK_T2_CHECK_HEAP} }
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
my $LLI = Chalk::CodeGen::Harness::LLI->lli;
require Chalk::CodeGen::Harness::TapDiff;

sub same ( $name, $src ) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "use v5.42; no warnings; our \$n = 0 + ( \$ENV{T2_N} // 120 );\n$src\n";
    close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    is( $r->{verdict}, 'SAME', $name ) or diag "$r->{why}\nT2: $r->{llvm}{out}\nperl: $r->{perl}{out}";
}

same '0 + $r'      => 'my %name; sub reg ($r, $v) { $name{ 0 + $r } = $v; return } sub f { my $x = [ $n ]; $name{ 0 + $x } = "x"; my $y = [ 2 ]; return $name{ 0 + $y } // "none" } print f(), "\n";';
same 'int $r' => 'my ( %s, $dup ); for my $i (1 .. 5) { my $x = [$i]; $s{ int $x } = $i; my $y = [$i]; $dup .= ( $s{ int $y } // 0 ) == $i ? "same " : "own " } print "$dup\n";';
same 'sprintf %d' => 'my ( %s, $dup ); for my $i (1 .. 5) { my $x = [$i]; $s{ sprintf "%d", $x } = $i; my $y = [$i]; $dup .= ( $s{ sprintf "%d", $y } // 0 ) == $i ? "same " : "own " } print "$dup\n";';
same 'an object keyed by its number' => 'package I; my %n; sub new ($c, $v) { my $s = bless {}, $c; $n{ $s + 0 } //= $v; return $s } sub v ($s) { return $n{ $s + 0 } } package main; my $t = ""; for my $i (1 .. 4) { my $o = I->new("v$i"); $t .= $o->v; my $p = I->new("w$i"); $t .= $p->v; %n = () } print "$t\n";';
same 'a float of it' => 'my ( %s, $dup ); for my $i (1 .. 5) { my $x = [$i]; $s{ $x * 1.0 } = $i; my $y = [$i]; $dup .= ( $s{ $y * 1.0 } // 0 ) == $i ? "same " : "own " } print "$dup\n";';
same 'two compared' => 'my $e = 0; for my $i (1 .. 5) { my ( $x, $y ) = ( [$i], [$i] ); my $z = $x; $e++ if $x == $z; $e++ if $x != $y } print "$e\n";';
done_testing;
