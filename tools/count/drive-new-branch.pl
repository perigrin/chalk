# ABOUTME: drive-old-branch.pl's program, with a package variable, strings and a branch, lowered through
# ABOUTME: the builder being written. perl -Ilib tools/count/drive-new-branch.pl prints the module (ab).
use 5.42.0;
use utf8;
use Chalk::IR::Analysis::Ranges ();
use Chalk::IR::NodeFactory;
use Chalk::MOP::Type;
use Chalk::Target::LLVM::Assembler;

# our $x = "a"; if ($x eq "a") { $x = $x . "b" } print $x;
my $f      = Chalk::IR::NodeFactory->new;
my $start  = $f->make('Start');
my $memory = $f->make('MemStart');
my $a      = $f->make( 'Constant', value => 'a', const_type => 'string' );
my $b      = $f->make( 'Constant', value => 'b', const_type => 'string' );
my %x      = ( package => 'main', sigil => '$', symbol => 'x' );
my $x      = $f->make( 'EntryDef', %x );
my $first  = $f->make( 'EntryWrite', inputs => [ $x, $a ], mem_in => $memory );
$first->set_control_in($start);
my $read = $f->make( 'EntryDef', %x, mem_in => $first );
my $same = $f->make( 'StrEq', inputs => [ $read, $a ] );
my $if   = $f->make( 'If', inputs => [ $first, $same ] );
$if->set_control_in($first);
my $then   = $f->make( 'Proj', inputs => [$if], index => 0 );
my $else   = $f->make( 'Proj', inputs => [$if], index => 1 );
my $joined = $f->make( 'Concat', inputs => [ $read, $b ] );
my $second = $f->make( 'EntryWrite', inputs => [ $x, $joined ], mem_in => $first );
$second->set_control_in($then);
my $region = $f->make( 'Region', inputs => [ $second, $else ] );
my $after  = $f->make( 'Phi', region => $region, inputs => [ $second, $first ], memory => 1 );
my $last   = $f->make( 'EntryDef', %x, mem_in => $after );
$_->set_stamp( Chalk::MOP::Type->named('Str') )     for $a, $b, $read, $joined, $last;
$_->set_stamp( Chalk::MOP::Type->named('Boolean') ) for $same;
my $print = $f->make( 'Print', inputs => [$last] );
$print->set_control_in($region);
my $ret = $f->make( 'Return', inputs => [$a] );
$ret->set_control_in($print);

# (the loader's work, which Builder::build does for a graph no loader has seen)
Chalk::IR::Analysis::Ranges::integer_intervals($ret);
print Chalk::Target::LLVM::Assembler->new( ret => $ret )->text;
