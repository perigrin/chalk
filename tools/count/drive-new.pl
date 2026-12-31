# ABOUTME: drive-old.pl's program lowered through the builder being written beside the one in use: what
# ABOUTME: the count reads for stage 1. perl -Ilib tools/count/drive-new.pl prints the module (4.5, then 1).
use 5.42.0;
use utf8;
use Chalk::IR::Analysis::Ranges ();
use Chalk::IR::NodeFactory;
use Chalk::MOP::Type;
use Chalk::Target::LLVM::Assembler;

my $f     = Chalk::IR::NodeFactory->new;
my $start = $f->make('Start');
my $seven = $f->make( 'Constant', value => 7, const_type => 'integer' );
my $two   = $f->make( 'Constant', value => 2, const_type => 'integer' );
my $sum   = $f->make( 'Add',    inputs => [ $seven, $two ] );
my $quot  = $f->make( 'Divide', inputs => [ $sum,   $two ] );
my $less  = $f->make( 'NumLt',  inputs => [ $two,   $sum ] );
$_->set_stamp( Chalk::MOP::Type->named('Int') ) for $seven, $two, $sum;
$quot->set_stamp( Chalk::MOP::Type->named('Num') );
$less->set_stamp( Chalk::MOP::Type->named('Boolean') );
my $print = $f->make( 'Print', inputs => [ $quot, $less ] );
$print->set_control_in($start);
my $ret = $f->make( 'Return', inputs => [$seven] );
$ret->set_control_in($print);

# (the loader's work, which Builder::build does for a graph no loader has seen)
Chalk::IR::Analysis::Ranges::integer_intervals($ret);
print Chalk::Target::LLVM::Assembler->new( ret => $ret )->text;
