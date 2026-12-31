# ABOUTME: One small program lowered through the builder in use: what the count reads for the baseline.
# ABOUTME: perl -Ilib tools/count/drive-old.pl prints the module's text (4.5, then 1).
use 5.42.0;
use utf8;
use Chalk::IR::NodeFactory;
use Chalk::MOP::Type;
use Chalk::Target::LLVM::Lower;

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

# (not lower_program: Rhei 43e7536 stops in its Choices pass, at a method called by a name in a variable, and this program has no choices)
my $b = bless { fn => { blocks => [], memo => {} }, strs => {} }, 'Chalk::Target::LLVM::Builder';
$b->build($ret);
Chalk::Target::LLVM::Lower::_own($b);
print Chalk::Target::LLVM::Printer::print_module($b);
