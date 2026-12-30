# ABOUTME: Chalk::IR::Analysis is the parent of every analysis of T1: run(\%graphs, ...) is what one
# ABOUTME: must define, and a child that does not dies by name. The analyses are its children.
use 5.42.0;
use experimental 'class';
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::IR::Analysis;
use Chalk::IR::Analysis::Flow;

class Chalk::Test::NoRun :isa(Chalk::IR::Analysis) { }

ok( !eval { Chalk::Test::NoRun->run( {} ); 1 }, 'an analysis with no run of its own dies' );
like( $@, qr/\AChalk::Test::NoRun defines no run/, '...by its name' );
ok( Chalk::IR::Analysis::Flow->isa('Chalk::IR::Analysis'), 'type inference is one' );
ok( Chalk::IR::Analysis::Flow->run( {} ), '...and runs' );

done_testing;
