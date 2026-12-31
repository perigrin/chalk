# ABOUTME: Chalk::Target::LLVM::Repr: the LLVM type of each T1 node of a straight-line program, worked
# ABOUTME: out in Order's order with nothing written on the graph: the builder in use's own answers.
use 5.42.0;
use utf8;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::IR::NodeFactory;
use Chalk::MOP::Type;
use Chalk::Test::NewPath;
use Chalk::Target::LLVM::Lower;
use Chalk::Target::LLVM::Assembler;    # (which loads the families)
use Chalk::Target::LLVM::Order;
use Chalk::Target::LLVM::Repr;

my $path = Chalk::Test::NewPath->new;
plan skip_all => 'perl5-son not found at ' . $path->son . ' (set PERL5_SON_LIB)' unless -f $path->son . '/B/SoN.pm';

my %ops = map { ( $_ => 1 ) } map { "Chalk::Target::LLVM::Lowering::$_"->new->ops } qw(Arithmetic Comparisons Constants Logic Print Strings Variables);
my $compared = 0;

# WHERE THE TWO DIFFER, and why the new one is right: a merge is typed by what each way in is, not by
# T1's stamp of it. 'operation new old'.
my %ruled = map { ( $_ => 0 ) } (
    'Phi %Slot double',       # an integer and a fraction: each kept as it is
    'Coerce %Slot %Str',      # ... and a string of that
    'Phi i64 double',         # two integers T1 stamps Num: exact, where a double is not past 2**53
    'Phi %Str %Slot',         # two strings of bytes: a way that may be anything else would be a %Slot
);
for my $source (
    q{my $x = 7; my $y = 2; print $x + $y, $x - $y, $x * $y, $x / $y, $x % $y, -$x;},
    q{my $s = "12"; print $s * 2.5 - 1, $s == 12, $s eq "12", $s lt "2";},
    q{my $x = 9223372036854775807; print $x + 1, $x <=> 1, !$x;},
    q{no warnings; my $n = "nan"; my $m = $n + 0; my $u; print $m <=> 1, 0.5 <=> 1, 1e15 <=> 2, 7.5 % 2, $u + 1, -$n, -7.5;},
    q{my $x = 0; my $u; print $x ? 1 : 2, $x ? 1 : 0.5, $x ? 0.25 : 0.5, $x ? "a" : 3, $x ? "a" : "b", $u // 5, $x || $x == 0, $x && $u, ( $x ? 1 : 2 ) + 1;},
    q{no warnings; my $s = "ab"; my $n = 3; my $u; print $s . $n, $s x $n, length $s, length $n, length $u, $s . $u, "\x{263a}" . $s, $n ** 2; my $t = $s; $t++; print $t x 2;},
    q{no warnings; our $x = 5; my $was = $x; $x = $x . "a"; our $u; print $was, $x, length $u, $x x 2; if ($was) { $x = 1 } print $x + 1;},
    q{my $x = 3; my $y = 1; if ( $x > 2 ) { $y = 4 } else { $y = $y + 1 } print $y * 2, $y;},
    q{my $s = "\x{e9}"; my $t = "\x{263a}"; print 18446744073709551615, $s cmp $t, $t eq "x", 1 == 1, (1 < 2) + 1, 1.5 + 1, 1e15 / 2, 9007199254740993 / 3;},
) {
    my ( $ret, $mop ) = $path->graph($source);
    my $order = Chalk::Target::LLVM::Order->new( ret => $ret, ops => \%ops );
    my @nodes = $order->nodes;
    my $repr  = Chalk::Target::LLVM::Repr->new( order => $order );
    my $ways  = $order->blocks > 1;
    # (every answer taken before the builder in use writes its own on the graph)
    my @types = map { $repr->type($_) } @nodes;
    is scalar( grep { defined $_->shape('type') } @nodes ), 0, 'nothing is written on the graph';
    ok defined Chalk::Target::LLVM::Lower->lower_program( $ret, mop => $mop ), 'the builder in use lowers it';
    for my $i ( 0 .. $#nodes ) {
        my $its = $nodes[$i]->shape('type') // next;
        my $op = $nodes[$i]->operation;
        next if $ways && exists $ruled{"$op $types[$i] $its"} && ++$ruled{"$op $types[$i] $its"};
        is $types[$i], $its, "$op is as the builder in use has it";
        $compared++;
    }
}
is_deeply [ grep { !$ruled{$_} } sort keys %ruled ], [], 'each difference is there';
ok $compared >= 40, "enough compared ($compared)";

# TYPES T1 COULD GIVE that no program above has: a graph made by hand.
my $f = Chalk::IR::NodeFactory->new;
sub stamped ( $stamp, $op, %of ) {
    my $node = $f->make( $op, %of );
    $node->set_stamp( Chalk::MOP::Type->named($stamp) );
    return $node;
}
my $half = stamped( 'Num', 'Constant', value => 0.5,                      const_type => 'number' );
my $text = stamped( 'Str', 'Constant', value => '12',                     const_type => 'string' );
my $deep = stamped( 'Int', 'Constant', value => '-99999999999999999999', const_type => 'integer' );
my $cmp  = stamped( 'Int', 'NumCmp', inputs => [ $half, $half ] );
my $num  = stamped( 'Num', 'Coerce', inputs => [$text], from_repr => 'Str', to_repr => 'Num' );
my $print = $f->make( 'Print', inputs => [ $cmp, $num, $deep ] );
my $end   = $f->make( 'Return', inputs => [$half] );
$print->set_control_in( $f->make('Start') );
$end->set_control_in($print);
my $repr = Chalk::Target::LLVM::Repr->new( order => Chalk::Target::LLVM::Order->new( ret => $end, ops => \%ops ) );
is $repr->type($cmp),  '%Slot',  '<=> of what may be a NaN is a scalar, whatever its stamp';
is $repr->type($num),  '%Slot',  'a number read from a string is a scalar';
is $repr->type($deep), 'double', 'an integer below IV_MIN is a double';

done_testing;
