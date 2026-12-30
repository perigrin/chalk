# ABOUTME: What a wire claims that a method returns: a program loads with any claim, and the types are the graph's.
# ABOUTME: Chalk::IR::Analysis::Flow does not read the claim.

use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;

use Chalk::IR::Loader ();

# A minimal hand-built wire: one class, one method returning an Int constant.
# Hand-built rather than produced, so the test can set the wire's claim
# INDEPENDENTLY of the graph.
sub wire_with_method_return_type ($claimed) {
    my %method_graph = (
        start   => 0,
        returns => [2],
        nodes   => [
            { id => 0, op => 'Start',    inputs => [] },
            { id => 1, op => 'Constant', inputs => [],
              stamp => Chalk::MOP::Type->named('Int'), fields => { value => 7, const_type => 'integer' } },
            { id => 2, op => 'Return',   inputs => [1] },
        ],
    );
    my $data = {
        version => 2, writer => 'chalk',
        methods => { 'P::m' => \%method_graph },
        classes => {
            P => {
                name    => 'P',
                fields  => [],
                methods => { m => 'P::m' },
                (defined $claimed
                    ? (method_return_types => { m => $claimed })
                    : ()),
            },
        },
    };
    return $data;
}

subtest 'the wire agreeing with the graph loads cleanly' => sub {
    my $json = wire_with_method_return_type('Int');
    my $graphs;
    ok lives { $graphs = Chalk::IR::Loader->load($json) },
        'loads without dying' or note $@;
    ok $graphs && $graphs->{'P::m'}, 'the method graph is present';
};

subtest 'Unknown on the wire defers to the loader' => sub {
    # The producer says Unknown when it cannot tell. That is not a
    # disagreement -- the loader has the whole program and may do better.
    my $json = wire_with_method_return_type('Unknown');
    ok lives { Chalk::IR::Loader->load($json) },
        'Unknown does not trip the assertion';
};

subtest 'a wire with NO type at all still loads' => sub {
    # Back-compat: a producer predating the sibling map emits no
    # method_return_types key. The loader must fall back to the graph walk.
    my $json = wire_with_method_return_type(undef);
    ok lives { Chalk::IR::Loader->load($json) },
        'an absent method_return_types map is tolerated';
};

subtest 'a wire SUPERTYPE loads' => sub {
    my $json = wire_with_method_return_type('Str');
    my $graphs;
    ok lives { $graphs = Chalk::IR::Loader->load($json) },
        'a wire Str over an Int-returning body loads' or note $@;
    ok $graphs && $graphs->{'P::m'}, 'the method graph is present';
};

# (Chalk::IR::Analysis::Flow types a method by its graph and never reads the claim, so a wrong one reaches nothing.)
subtest 'a claim that the graph contradicts is not used' => sub {
    my $graphs = Chalk::IR::Loader->load( wire_with_method_return_type('Code') );
    is $graphs->{'P::m'}->returns->[0]->inputs->[-1]->stamp_name, 'Int', 'the value that it returns is an Int';
};

done_testing;
