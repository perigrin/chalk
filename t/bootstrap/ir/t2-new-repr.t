# ABOUTME: Chalk::Target::LLVM::Repr: the LLVM type of each T1 node of a straight-line program, worked
# ABOUTME: out in Order's order with nothing written on the graph: the builder in use's own answers.
use 5.42.0;
use utf8;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::NewPath;
use Chalk::Target::LLVM::Lower;
use Chalk::Target::LLVM::Order;
use Chalk::Target::LLVM::Repr;

my $path = Chalk::Test::NewPath->new;
plan skip_all => 'perl5-son not found at ' . $path->son . ' (set PERL5_SON_LIB)' unless -f $path->son . '/B/SoN.pm';

my %ops = map { ( $_ => 1 ) } qw(
    Constant Add Subtract Multiply Divide Modulo Negate Coerce Print Not
    NumLt NumGt NumLe NumGe NumEq NumNe NumCmp StrEq StrNe StrLt StrGt StrLe StrGe StrCmp
);
my $compared = 0;
for my $source (
    q{my $x = 7; my $y = 2; print $x + $y, $x - $y, $x * $y, $x / $y, $x % $y, -$x;},
    q{my $s = "12"; print $s * 2.5 - 1, $s == 12, $s eq "12", $s lt "2";},
    q{my $x = 9223372036854775807; print $x + 1, $x <=> 1, !$x;},
) {
    my ( $ret, $mop ) = $path->graph($source);
    my $order = Chalk::Target::LLVM::Order->new( ret => $ret, ops => \%ops );
    my @nodes = $order->nodes;
    my $repr  = Chalk::Target::LLVM::Repr->new( order => $order );
    # (every answer taken before the builder in use writes its own on the graph)
    my @types = map { $repr->type($_) } @nodes;
    is scalar( grep { defined $_->shape('type') } @nodes ), 0, 'nothing is written on the graph';
    ok defined Chalk::Target::LLVM::Lower->lower_program( $ret, mop => $mop ), 'the builder in use lowers it';
    for my $i ( 0 .. $#nodes ) {
        my $its = $nodes[$i]->shape('type') // next;
        is $types[$i], $its, $nodes[$i]->operation . ' is as the builder in use has it';
        $compared++;
    }
}
ok $compared >= 20, "enough compared ($compared)";

done_testing;
