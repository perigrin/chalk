# ABOUTME: `%a = %b = LIST`, `@x = @y = ()`, of fields and through references: each takes what the one before it was
# ABOUTME: assigned, a copy.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

sub tap ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "use v5.42; use experimental 'class'; no warnings; $src\n"; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

for my $src (
    q{use v5.42; use experimental 'class'; no warnings; my $ev = eval { die "x\n" if @ARGV; 1 };
class I { field %u; field %a; field %c; method add ($k) { $u{$k} = $a{$k} = $c{$k} = 1 } method clear { %u = %a = %c = () } method n { keys(%u) + keys(%a) . "/" . keys(%c) } } my $i = I->new; $i->add("x"); $i->add("y"); print $i->n; $i->clear; print $i->n, "\n";
},
    q{use v5.42; use experimental 'class'; no warnings; my $ev = eval { die "x\n" if @ARGV; 1 };
class I { field %u; field %a; field @x; field @y; method set { %u = %a = (a => 1, b => 2, a => 3); @x = @y = (3, 4, 5); $a{a} = 9; push @y, 6; return $self } method s { join ",", (map { "$_$u{$_}" } sort keys %u), $a{a}, "@x", "@y" } method z { @x = @y = () } method v { my $n = $self->z; my @l = $self->z; return $n . @l . @x . @y } } my $i = I->new; print $i->set->s, "\n", $i->v, $i->s, "\n"; my $r = [1]; my $q = [2]; sub f ($r, $q) { $r->@* = $q->@* = (7, 8); push $q->@*, 1; return "@$r|@$q" } print f($r, $q), "\n";
},
    # (scalars bound a second time, by an assign that lists what the one before it stored: a read before is the first's)
    q{my @a = (1,2,3); my ($x,$y) = @a[1,2]; ($x,$y) = @a[0,1] = ($y,$x); print "$x$y@a\n";},
    q{my @a = (1,2,3); my ($x,$y) = @a[1,2]; my $k = $x; ($x,$y) = @a[0,1] = ($y,$x); print "$k$x$y@a\n"; $x++; print "$x$y\n";},
    q{my %h = (p=>1,q=>2); my ($x,$y) = @h{qw(p q)}; ($x,$y) = @h{qw(p q)} = ($y,$x); print "$x$y$h{p}$h{q}\n";},
) { my $r = tap($src); is $r->{verdict}, 'SAME', $src or diag $r->{why} // explain $r; }

done_testing;
