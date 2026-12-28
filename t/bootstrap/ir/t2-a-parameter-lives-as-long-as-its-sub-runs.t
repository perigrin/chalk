# ABOUTME: A parameter lives as long as its sub runs, though the sub empties what its caller held it in: called as a
# ABOUTME: method, by `can`, through a code reference or by name. (No heap check here: a block freed is used again.)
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

my $L = 'package L; sub new ($c, $v, $x) { return bless { v => $v, next => $x }, $c } ';
same 'a list node unlinked'      => $L . 'sub unlink_next ($s, $x) { $s->{next} = $x->{next}; my @j = map { "j$_$n" } 1 .. 5; return $x->{v} } package main; my $l = L->new( "a$n", L->new( "b$n", undef ) ); print $l->unlink_next( $l->{next} ), "\n";';
same 'a method named at run time' => 'package Q; sub kill ($s, $x) { $s->{k} = undef; my @j = map { ["j$_$n"] } 1 .. 5; return $x->[0] } package main; my $o = bless { k => [ "kk" . $n ] }, "Q"; my $m = "kill"; print $o->$m( $o->{k} ), "\n";';
same 'found by can'              => 'my $x = "a$n"; sub m1 ($y) { undef $x; my @j = map { "j$_$n" } 1 .. 5; return $y } my $t = main->can("m1")->($x); print "$t\n";';
same 'through a code reference'  => 'our @g = ( "g$n" ); sub f ($x) { @g = (); my @j = map { "j$_$n" } 1 .. 5; return "$x@j" } my $c = \&f; print $c->( $g[0] ), "\n";';
same 'an element of an array'    => 'our @a = ( "a$n", "b$n" ); package W; sub go ($s, $v) { $a[1] = "c$n"; my @j = map { "j$_$n" } 1 .. 5; return $v } package main; print W->go( $a[1] ), "\n"; for my $e (@a) { print W->go($e), "\n" }';
same 'and by name'               => 'our @g = ( "g$n" ); sub f ($x) { @g = (); my @j = map { "j$_$n" } 1 .. 5; return "$x@j" } print f( $g[0] ), "\n";';
done_testing;
