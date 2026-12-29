# ABOUTME: `$x->n` after `($x, $y) = ($y, $x)` calls it on what $x holds now: B::SoN looked the value up twice, as if
# ABOUTME: what $y had held were a read of $y. And a loop control in a bare block inside a loop leaves the block alone.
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

my $G = 'package G { sub new ($c, $n) { return bless [$n], $c } sub n ($s) { return $s->[0] } } my ($x, $y) = ( G->new(1), G->new(2) ); ';
same 'swapped'                    => $G . '($x, $y) = ($y, $x); print $x->n, $y->n, "\n";';
same 'swapped twice'              => $G . '($x, $y) = ($y, $x); print $x->n; ($x, $y) = ($y, $x); print $x->n, $y->n, "\n";';
same 'moved, the other undef'     => $G . '($x, $y) = (undef, $x); print $y->n, $x // "u", "\n";';
same 'by a third'                 => $G . 'my $t = $x; $x = $y; $y = $t; print $x->n, $y->n, $t->n, "\n";';
same 'a method named at run time' => $G . 'my $m = "n"; ($x, $y) = ($y, $x); print $x->$m, $y->$m, "\n";';
same 'in a sub, from its list'    => $G . 'sub f { my ($p, $q) = @_; ($p, $q) = ($q, $p); return $p->n . $q->n } print f($x, $y), "\n";';
same 'its arguments, elements'   => 'sub f { my ($p, $q) = @_; ($p, $q) = ($q, $p); return $p->[0] . $q->[0] } print f([1], [2]), "\n";';
same 'an array\'s, elements'      => 'sub f ($r) { my ($p, $q) = @$r; ($p, $q) = ($q, $p); return $p->[0] . $q->[0] } print f([[1], [2]]), "\n";';
same 'three times'                => 'sub f { my ($p, $q) = @_; my $k = $p; ($p, $q) = ($q, $p); my $l = $p; ($p, $q) = ($q, 7); return "$p->[0]$q$k->[0]$l->[0]" } print f([1], [2]), "\n";';

# (the block runs once: `last` and `next` leave it, not the loop)
for my $case (
    [ 'after a next if' => 'for my $i (1 .. 2) { next if $i == 5; { last if $i == 1; print "a " } print "$i " }' ],
    [ 'in an if'        => 'for my $i (1 .. 3) { if ($i < 3) { { next if $i == 1; print "a " } print "b " } print "$i " }' ],
    [ 'in a while'      => 'my $n = 0; while ($n < 3) { $n++; if ($n > 1) { { last if $n == 2; print "a " } } print "$n " }' ],
) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "use v5.42;\n$case->[1]\n";
    close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    ok( $r->{verdict} eq 'SAME' || $r->{verdict} eq 'REFUSED' && $r->{why} =~ /a bare block with a next\/last\/redo inside a loop body/, "$case->[0]: right, or refused by name" )
        or diag "$r->{verdict} $r->{why}\nT2: $r->{llvm}{out}\nperl: $r->{perl}{out}";
}
done_testing;
