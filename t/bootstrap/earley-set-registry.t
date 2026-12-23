# ABOUTME: The Earley parser is made and parses repetitive input, and its scan and gc stats
# ABOUTME: accessors answer after a parse.
use 5.42.0;
use utf8;
use lib 'lib', 't/lib';
use Test::Chalk;

use Chalk::Grammar::Rule;
use Chalk::Grammar::Symbol;
use Chalk::Bootstrap::Earley;
use Chalk::Bootstrap::Semiring::Boolean;

# Helper to create terminal symbol
sub terminal($value) {
    return Chalk::Grammar::Symbol->new(
        type  => 'terminal',
        value => $value,
    );
}

# Helper to create reference symbol (nonterminal)
sub reference($value) {
    return Chalk::Grammar::Symbol->new(
        type  => 'reference',
        value => $value,
    );
}

my $grammar = [
    Chalk::Grammar::Rule->new(
        name        => 'Program',
        expressions => [
            [reference('Statement')],
            [reference('Program'), terminal(';'), reference('Statement')],
        ],
    ),
    Chalk::Grammar::Rule->new(
        name        => 'Statement',
        expressions => [[terminal('\\w+'), terminal('='), terminal('\\d+')]],
    ),
];

my $semiring = Chalk::Bootstrap::Semiring::Boolean->new();

# Test 1: parser constructs
{
    my $parser = Chalk::Bootstrap::Earley->new(
        grammar  => $grammar,
        semiring => $semiring,
    );
    ok(defined $parser, "parser constructs");
}

# Test 2: repetitive input still parses
{
    my $parser = Chalk::Bootstrap::Earley->new(
        grammar  => $grammar,
        semiring => $semiring,
    );
    ok($parser->parse('x=1'), "single statement parses correctly");
    ok($parser->parse('x=1;y=2;z=3;a=4;b=5'), "repetitive input parses correctly");
}

# Test 3: the stats accessors still work
{
    my $parser = Chalk::Bootstrap::Earley->new(
        grammar  => $grammar,
        semiring => $semiring,
    );
    $parser->parse('x=1');
    ok($parser->can('scan_stats'),  "scan_stats accessor still present");
    ok($parser->can('gc_stats'),    "gc_stats accessor still present");
    my $scan = $parser->scan_stats();
    ok(defined $scan, "scan_stats returns defined value");
    ok(exists $scan->{total_matches}, "scan_stats has total_matches key");
}

done_testing;
