# ABOUTME: B::SoN's AliasList of a slice -- a foreach, map or grep over one whose body may store its
# ABOUTME: alias -- is the elements themselves, as is a ?:'s of an array and a grep: T2 stores through them.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::TapDiff ();

for my $c (
    [ 'a foreach over an array slice', 'my @a = (1, 2, 3); for my $x (@a[1, 2]) { $a[2] = 9; $x .= "f" } print "@a\n";' ],
    [ 'a foreach over a hash slice',   'my %h = (a => 1, b => 2); sub w { $h{b} = 5 } for my $x (@h{qw(a b)}) { w(); $x .= "f" } print "$h{a} $h{b}\n";' ],
    [ 'a grep over an array slice',    'my @a = (1, 2, 3); my @k = grep { $_ *= 2 } @a[1, 2]; print "@a @k\n";' ],
    [ 'a map over an array slice',     'my @a = (1, 2, 3); my @k = map { $_ .= "m"; $_ } @a[0, 2]; print "@a @k\n";' ],
    [ 'a grep calling a writer',       'my $r = [1, 2, 3]; sub w { $_[0] .= "w"; 1 } my $n = grep { w($_) } $r->@[1, 2]; print "@$r $n\n";' ],
    [ 'a map whose body shifts the array',     'my $n = [1, 2, 3]; sub sh { shift @$n; 0 } my @x = map { sh(); $_ * 2 } $n->@[0, 1]; print "@x\n";' ],
    [ 'a ?: of an array and a grep: the array',  'my @a = (1, 2, 3); my $c = 1; $_ *= 10 for $c ? @a : grep { $_ > 1 } @a; print "@a\n";' ],
    [ 'a ?: of an array and a grep: the grep',   'my @a = (1, 2, 3); my $c = 0; for my $x ($c ? @a : grep { $_ > 1 } @a) { $x *= 10 } print "@a\n";' ],
    [ 'a ?: of them, handed to a code value',    'my @a = (1, 2, 3); my $c = shift(@ARGV) // 0; my $w = sub { $_[0] .= "w" }; $w->($_) for $c ? @a : grep { $_ > 1 } @a; print "@a\n";' ],
) {
    my ( $name, $src ) = @$c;
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "$src\n";
    close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    is $r->{verdict}, 'SAME', $name or diag $r->{why};
}

done_testing;
