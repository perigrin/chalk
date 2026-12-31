# ABOUTME: Programs with branches through the LLVM builder that is being written: if and else, and ?:, //, ||
# ABOUTME: and && made branches. Order's blocks are checked by themselves; whole programs against perl.
use 5.42.0;
use utf8;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::CodeGen::Harness::LLI;
use Chalk::Test::NewPath;
use Chalk::IR::NodeFactory;
use Chalk::Target::LLVM::Assembler;    # (which loads the families)
use Chalk::Target::LLVM::Order;

my $path = Chalk::Test::NewPath->new;
plan skip_all => 'perl5-son not found at ' . $path->son . ' (set PERL5_SON_LIB)' unless -f $path->son . '/B/SoN.pm';
plan skip_all => 'no lli' unless Chalk::CodeGen::Harness::LLI->lli;

my %ops = map { ( $_ => 1 ) } map { "Chalk::Target::LLVM::Lowering::$_"->new->ops } qw(Arithmetic Comparisons Constants Logic Print Strings Variables);
sub order_of ($source) {
    my ($ret) = $path->graph($source);
    return Chalk::Target::LLVM::Order->new( ret => $ret, ops => \%ops );
}

my @programs = (
    # A value only one way may make: a division that may die.
    q{my $d = 0; print $d ? 1 / $d : 0; print "\n";},
    q{my $d = 4; print $d ? 1 / $d : 0; print "\n";},
    q{my $d = 0; print "a\n"; print $d ? 0 : 1 / $d; print "b\n";},
    # The left side's own value is kept, not its truth.
    ( map { my $or = $_; 'no warnings; ' . join '', map { qq/{ my \$u = $_; my \$r = \$u $or 5; print "[", \$r, "]", \$u $or "x", "\\n"; }/ } '0', '""', '"0.0"', '"0"', 'undef', '7' } '//', '||', '&&' ),
    # Choices in choices.
    q{my $a = 1; my $b = 0; print $a ? $b ? "p" : "q" : "r"; print $b ? "s" : $a ? "t" : "u";},
    q{my $a = 1; my $b = 0; print +( $a ? $b : 7 ) ? "p" : "q";},
    q{my $a = 0; my $c = $a ? 3 : 4; print $c, $c + 1, $c * $c;},
    q{my $a = 0; my $u; print 5 + ( $a ? 5 : 6 ), $u // 5, 5;},
    q{my $a = 0; my $b = 2; print $a || $b && 9, "|", ( $a && $b ) || "z", "|", !( $a || $b ), "|";},
    # if and else.
    q{my $x = 3; if ( $x > 2 ) { print "big" } else { print "small" } print "\n";},
    q{my $x = 1; if ( $x > 2 ) { print "big" } else { print "small" } print "\n";},
    q{my $x = 1; unless ( $x > 2 ) { print "small" } print "\n";},
    q{my $x = 5; if ( $x > 2 ) { print "a" } if ( $x > 9 ) { print "b" } else { } print "c";},
    q{my $x = 5; my $y = 0; if ($x) { if ($y) { print "a" } else { print "b" } print "c" } elsif ($y) { print "d" } print "e";},
    q{my $x = 5; my $y = 1; if ($x) { $y = 2 } else { $y = 3 } print $y; if ( $y == 3 ) { $y = "z" } print $y;},
    # Ways of different types.
    q{my $x = 0; print $x ? 1 : "one", $x ? 1 : 0.5, $x ? "a" : 1 == 1, $x ? 1 : 1 == 2, "|";},
    q{my $x = 1; print $x ? 1 : "one", $x ? 1 : 0.5, $x ? "a" : 1 == 1, $x ? 1 : 1 == 2, "|";},
    q{no warnings; my $x = 1; my $r = $x ? "12abc" : 7; print $r + 1; print $r;},
    q{my $x = 1; my $r = $x ? "\x{e9}" : "b"; print $r eq "\x{e9}", $r;},
);

for my $source (@programs) {
    my $order  = eval { order_of($source) } or diag $@;
    my @blocks = $order ? $order->blocks : ();
    ok scalar @blocks > 1, "more than one block: $source";
    my ( $want, $got ) = ( $path->perl($source), eval { $path->run($source) } );
    is $got->{out},  $want->{out},  '... stdout' or diag $@ || $got->{err};
    is $got->{exit}, $want->{exit}, '... and exit status';
}
is $path->run( $programs[2] )->{exit}, 255, 'the arm that divides by zero dies';

subtest 'the blocks' => sub {
    for my $source (@programs) {
        my $order = order_of($source);
        my ( %index, %over, %before, %seen );
        my @blocks = $order->blocks;
        $index{ refaddr( $blocks[$_] ) } = $_ for 0 .. $#blocks;
        for my $block (@blocks) { push $before{ refaddr($_) }->@*, $block for $block->next }
        my $bad = 0;
        for my $block (@blocks) {
            my $me   = refaddr($block);
            my @from = ( $before{$me} // [] )->@*;
            $bad++ if grep { $index{ refaddr($_) } >= $index{$me} } @from;                # (each after all that go to it)
            my %count;
            $count{$_}++ for map { keys $over{ refaddr($_) }->%* } @from;
            $over{$me} = { $me => 1, map { ( $_ => 1 ) } grep { $count{$_} == @from } keys %count };
            for my $phi ( $block->phis ) {
                $bad += grep { !$over{ refaddr($_) }{ $seen{ refaddr( $order->way( $phi, $_ ) ) } // 'none' } } @from;
                $seen{ refaddr($phi) } = $me;
            }
            for my $node ( $block->nodes ) {
                $bad++ if grep { !$over{$me}{ $seen{ refaddr($_) } // 'none' } } $order->operands($node);
                $bad++ if exists $seen{ refaddr($node) };
                $seen{ refaddr($node) } = $me;
            }
            $bad++ if $block->test && !$over{$me}{ $seen{ refaddr( $block->test ) } // 'none' };
            $bad++ if ( $block->test ? 2 : 1 ) < $block->next;
        }
        is $bad, 0, "each operand before its use, on every way: $source";
        is scalar( $order->nodes ), scalar( keys %seen ), '... and nodes gives them all';
    }
};

my $REFUSED = 'T2: out of its slices \(';
like dies { order_of('my $i = 0; while ( $i < 3 ) { print $i; $i = $i + 1 }') }, qr/$REFUSED.*loop/, 'a loop is refused';
like dies { order_of('my $d = 0; my $i = 1; while ($i) { $i = 0 } print "x";') }, qr/$REFUSED.*loop/, '... whose values nothing reads, too';
like dies { order_of('my $d = 0; eval { print 1 / $d }; print "x";') }, qr/$REFUSED.*eval/, 'an eval is refused';
like dies { order_of('our $x = 1; eval { $x = 2; print "a" }; print $x;') }, qr/$REFUSED.*eval/, '... one that cannot die, too';
like dies { order_of('my $c = shift; my ( $x, $y ) = ( 1, 2 ); ( $c ? $x : $y ) = 5; print $x, $y;') }, qr/$REFUSED/, 'a choice of variables is refused';
like dies { order_of('print "a"; die "x";') }, qr/${REFUSED}a die\)/, 'a die is refused';
like dies { order_of('my $d = 0; if ($d) { print 1 / $d } print "a"; if ($d) { print 1 / $d } print "b";') }, qr/${REFUSED}a \w+ with no one place/, 'a value of two arms that Schedule cannot place is refused';

like dies { order_of('our $c = 1; my $m = 0; if ($c) { $m = $c } print "end";') }, qr/${REFUSED}a TernaryExpr that is no branch/, 'a choice Choices leaves alone is refused';

# WHAT MAY STOP THE PROGRAM, written in two arms: T1 has one node for it, whose place is above both, where perl does not run it.
for my $case (
    [ Divide => 'my $d = 0; print $d ? 1 / $d : 5; print $d ? 1 / $d : 6;' ],
    [ Divide => 'my $n = 0; my $t = 3; my $avg = $n ? $t / $n : 0; my $pct = $n ? 100 * ( $t / $n ) : 0; print "$avg $pct\n";' ],
    [ Modulo => 'my $d = 0; print $d ? 10 % $d : 5; print $d ? 10 % $d : 6;' ],
    [ Repeat => 'my $n = 1e15; print $n < 10 ? "a" x $n : "b"; print $n < 10 ? "a" x $n : "c";' ],
    [ Negate => 'my $n = "-x"; my $c = 0; print $c ? -$n : "b"; print $c ? -$n : "c";' ],
) {
    like dies { order_of( $case->[1] ) }, qr/${REFUSED}a $case->[0] wanted only on some ways from its place/, "not run where perl does not: $case->[1]";
}
like dies { order_of('our $g = "00"; my $r = $g ? 1 / $g : 0; print "end";') }, qr/${REFUSED}a Divide whose value nothing uses/, 'a division perl runs for its death alone is refused';
unlike dies { order_of('our $g = "00"; my $n = 3; my $r = $g ? "a" x $n : 0; print "end";') }, qr/whose value nothing uses/, '... not a repeat, of which perl does not die';
for my $source ( 'my $d = 4; print 1 / $d; print $d ? 1 / $d : 6;', 'my $d = 4; my $q = 8 / $d; print $q, $d ? $q : 1, $d ? $q + 1 : 2;', 'my $d = 4; my $q = $d ? 8 / $d : 0; print $q, $q + 1;' ) {
    is eval { $path->run($source)->{out} }, $path->perl($source)->{out}, "run on every way anyway: $source" or diag $@;
}

subtest 'control that does not reach the Return' => sub {
    my $f     = Chalk::IR::NodeFactory->new;
    my $one   = $f->make( 'Constant', value => 1, const_type => 'integer' );
    my $first = $f->make( 'Print', inputs => [$one] );
    $first->set_control_in( $f->make('Start') );
    my $if = $f->make( 'If', inputs => [ $first, $one ] );
    $if->set_control_in($first);
    my ( $yes, $no ) = map { $f->make( 'Proj', inputs => [$if], index => $_ ) } 0, 1;
    my $lost = $f->make( 'Print', inputs => [$one] );
    $lost->set_control_in($no);
    my $ret = $f->make( 'Return', inputs => [$one] );
    $ret->set_control_in($yes);
    like dies { Chalk::Target::LLVM::Order->new( ret => $ret, ops => \%ops ) }, qr/${REFUSED}a Proj that control does not come back from/, 'is refused';
};

done_testing;
