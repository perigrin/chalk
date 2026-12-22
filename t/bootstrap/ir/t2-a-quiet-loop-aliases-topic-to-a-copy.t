# ABOUTME: Where the program writes $_ elsewhere, a loop whose body (and all it calls) writes no $_
# ABOUTME: and stores into no element aliases $_ to a copy of its item: perl's answer, not refused.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

# FOUND SELF-HOSTING (lib/Chalk/IR/Serialize/WireReads.pm, check's
# $stores_beyond_own: a grep over `( $op eq 'Assign' ? $targets->($_) : $op
# eq 'Call' ? @$in : () )`, in a program that writes $_ elsewhere).

my sub tap ($prog) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $prog; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

my $r = tap(<<'EOP');
use v5.36; my %by = (1 => { op => 'Subscript', inputs => [3] }, 3 => { op => 'ArgsSource' }, 2 => { op => 'X' });
my $targets = sub ($n) { ( $n->{t} // [] )->@[ 0 .. 0 ] };
my $container = sub ($n) { $by{ $n->{inputs}[0] // '' } };
sub w { $_ = 'gone'; 1 }
my $n = 0;
for my $node ({ op => 'Assign', t => [1] }, { op => 'Call', in => [2, 1] }, { op => 'Y' }) {
    my ( $op, $in ) = ( $node->{op}, $node->{in} // [] );

    $n += grep {
        my ( $x, $elem ) = ( $by{$_}, 0 );
        ( $x, $elem ) = ( $container->($x), 1 ) while $x && $x->{op} eq 'Subscript';
        $elem && $x && $x->{op} eq 'ArgsSource'
    } grep { defined && !ref } ( $op eq 'Assign' ? $targets->($node) : $op eq 'Call' ? @$in : () );
}
w(); print "$n\n";
EOP
is $r->{verdict}, 'SAME', 'a grep over a merge, its body quiet, $_ written elsewhere' or diag $r->{why} // explain $r;

# NEVER WRONG: a body that writes $_ (through a sub it calls), or stores into
# an element by another name, keeps $_ the item itself.
$r = tap(q{use v5.36; my @a = (1, 2); sub bump { $_ .= "!" } for my $c (0, 1) { for ( $c ? @a : () ) { bump() } } print "@a\n";});
isnt $r->{verdict}, 'DIFFERS', 'a sub the body calls writes $_' or diag explain $r;
$r = tap(q{use v5.36; my @a = (1, 2); my $o = ''; $_ = 'x' for my @z = (0); for my $c (0, 1) { for ( $c ? @a : () ) { $a[1] = 7; $o .= $_ } } print "$o @a\n";});
isnt $r->{verdict}, 'DIFFERS', 'the body stores into the element by its name' or diag explain $r;

# A RANGE'S COUNTER, `for (1 .. $n)`, is no variable: $_ a fresh copy of it
# each pass, written or not, in a program that writes $_ elsewhere, and a sub it calls shifts @_.
$r = tap(q{sub w { $_ = "x" } sub g { my $v = shift; return $v } for (1 .. 3) { print g($_) . $_ } print "\n"; my $n = 2; for (1 .. $n) { print $_ + 1 } print "\n";});
is $r->{verdict}, 'SAME', 'a range\'s counter, read: $_ its copy' or diag $r->{why} // explain $r;
$r = tap(q{sub w { $_ = "x" } sub g { my $v = shift; return $v } for (1 .. 3) { $_ *= 2; print g($_) . $_ } print "\n";});
is $r->{verdict}, 'SAME', 'a range\'s counter, written: $_ its copy' or diag $r->{why} // explain $r;

done_testing;
