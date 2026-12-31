# ABOUTME: Chalk::Target::LLVM::Order: a straight-line program's nodes in the order they are lowered:
# ABOUTME: operands first, what is pinned where it runs, and what no family lowers refused by name.
use 5.42.0;
use utf8;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::IR::NodeFactory;
use Chalk::Test::NewPath;
use Chalk::Target::LLVM::Assembler;    # (which loads the families)
use Chalk::Target::LLVM::Order;

my $path = Chalk::Test::NewPath->new;
plan skip_all => 'perl5-son not found at ' . $path->son . ' (set PERL5_SON_LIB)' unless -f $path->son . '/B/SoN.pm';

my %ops = map { ( $_ => 1 ) } map { "Chalk::Target::LLVM::Lowering::$_"->new->ops } qw(Arithmetic Comparisons Constants Print);
sub order_of ($source) {
    my ($ret) = $path->graph($source);
    return Chalk::Target::LLVM::Order->new( ret => $ret, ops => \%ops );
}

my $order = order_of('my $x = 7; my $y = 2; print $x + $y; print $x / $y;');
my @nodes = $order->nodes;
my %at;
$at{ refaddr( $nodes[$_] ) } = $_ for 0 .. $#nodes;
is scalar keys %at, scalar @nodes, 'each node is listed once';
is_deeply [ grep { $_->operation =~ /\A(?:Start|MemStart|Return)\z/ } @nodes ], [], 'none that nothing lowers';
for my $node (@nodes) {
    my @late = grep { ( $at{ refaddr($_) } // @nodes ) >= $at{ refaddr($node) } } $order->operands($node);
    is scalar @late, 0, $node->operation . ': its operands come first';
}
my ($print)  = grep { $nodes[$_]->operation eq 'Print' } 0 .. $#nodes;
my ($divide) = grep { $nodes[$_]->operation eq 'Divide' } 0 .. $#nodes;
ok $print < $divide, 'a division that may die stands after the print before it';

# A DIVISION NOTHING READS still dies where it stands: it is pinned, so it is listed.
is scalar( grep { $_->operation eq 'Divide' } order_of('my $z = 0; my $q = 1 / $z; print "after"; print "end";')->nodes ), 1, 'one nothing reads is listed';

my ($sum) = grep { $_->operation eq 'Add' } order_of('my $s = "12"; my $t = "3"; print $s + $t;')->nodes;
ok $sum, 'a sum of strings';
is_deeply [ map { $_->operation } $order->operands($sum) ], [ 'Constant', 'Constant' ], '... reads them through their numeric coercions';

my $REFUSED = 'T2: out of its slices \(';
like dies { order_of('my $x = 7; print $x + 1; my @a = (1); print $a[0];') }, qr/$REFUSED/, 'one unsupported node refuses the program';
like dies { order_of('my $x = shift; if ($x) { print 1 } else { print 2 } print 3;') }, qr/$REFUSED/, 'so does a branch';
like dies { order_of('BEGIN { print 1 } print 2;') }, qr/$REFUSED.*BEGIN/, 'a phase block refuses it';

# CONTROL THAT FORKS with no If (B::SoN makes none of a straight line): a graph made by hand.
$path->graph('print 1;');    # (the loader keeps the last program's phase blocks)
my $f     = Chalk::IR::NodeFactory->new;
my $start = $f->make('Start');
my $one   = $f->make( 'Constant', value => 1, const_type => 'integer' );
my ( $print_1, $divide_1, $end ) = map { $f->make( $_, inputs => [ $one, $one ] ) } qw(Print Divide Return);
$_->set_control_in($start) for $print_1, $divide_1;
$end->set_control_in($print_1);
like dies { Chalk::Target::LLVM::Order->new( ret => $end, ops => \%ops ) }, qr/$REFUSED.*2 successors/, 'control that forks';

done_testing;
