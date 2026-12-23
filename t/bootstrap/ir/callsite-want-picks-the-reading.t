# ABOUTME: A callsite's want selects which of a callee's two return readings it takes.
# ABOUTME: scalar takes Return inputs[1]; list and void take inputs[0].
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;

use JSON::PP ();   # the fixture is JSON text; the loader takes the decoded wire
use Chalk::IR::Serialize::JSON;
use Chalk::IR::Analysis;
use Chalk::IR::Node::Return;

# A list-returning sub carries BOTH readings, because it is compiled once and
# cannot see its caller's context -- perl leaves entersub's context slot empty
# for a call in last-operand position, which is why `wantarray` is a runtime
# function. The CALLSITE states its own context, and picking between the two
# readings is the consumer's job:
#
#   Return inputs[0]   the LIST reading: all N values
#   Return inputs[1]   the SCALAR reading, or absent
#
# Measured against perl 5.42.0 -- these are the numbers this selection has to
# produce:
#
#   sub lit { return (10,20,30) }             my $s = lit()  -> 30
#   sub agg { my @a=(10,20,30); return @a }   my $s = agg()  ->  3
#   sub mix { my @x=(10,20); return (99,@x) } my $s = mix()  ->  2
#
# `mix` is the discriminating case: taking the last ELEMENT of the flattened
# list gives 20 where perl gives 2. The rule is the comma operator's -- the
# last OPERAND read in scalar context -- and the producer has already applied
# it, so the consumer's whole job is to take the right slot.
#
# A CONSUMER THAT ALWAYS TAKES value() IS WRONG FOR EVERY SCALAR CALLSITE and
# right for every list one, so a fixture with only list-context calls cannot
# tell a correct consumer from a broken one. The fixture here calls lit() in
# BOTH contexts for exactly that reason.

my $FIXTURE = 't/bootstrap/ir/data/list-return.json';

my $wire = do {
    open my $fh, '<', $FIXTURE or die "fixture missing: $!", "\n";
    local $/; <$fh>;
};

my $graphs = Chalk::IR::Serialize::JSON->from_json( JSON::PP->new->utf8->decode($wire) );

sub calls_in {
    my ($graph) = @_;
    return grep {
        blessed($_) && $_->can('operation') && $_->operation eq 'Call'
            && $_->can('name') && defined $_->name
    } $graph->nodes->@*;
}

subtest 'the reading a callsite takes follows its want' => sub {
    my $prog = $graphs->{'main::__PROGRAM__'} or die 'no program graph', "\n";

    my %by_want;
    for my $c (calls_in($prog)) {
        next unless defined $c->want;
        push $by_want{ $c->want }->@*, $c;
    }

    # The fixture calls lit() scalar AND list, and mix() void. Assert the
    # three are DISTINCT rather than that each has a value -- a per-call check
    # passes when every call reports the same thing, which is the bug that
    # would make `want` worthless.
    is_deeply([sort keys %by_want], ['list', 'scalar', 'void'],
        'the fixture exercises all three contexts');

    for my $want (sort keys %by_want) {
        for my $call ($by_want{$want}->@*) {
            my $callee = $graphs->{ $call->name } or next;

            my ($ret) = grep {
                blessed($_) && $_->can('operation') && $_->operation eq 'Return'
            } $callee->returns->@*;
            ok($ret, $call->name . " ($want) has a Return") or next;

            my $taken = Chalk::IR::Analysis::return_reading_for_want($ret, $want);

            if ($want eq 'scalar' && defined $ret->scalar_value) {
                is($taken, $ret->scalar_value,
                    $call->name . " in scalar context takes the SCALAR face");
                isnt($taken, $ret->value,
                    $call->name . " in scalar context does NOT take the list reading");
            }
            else {
                is($taken, $ret->value,
                    $call->name . " in $want context takes the list reading");
            }
        }
    }
};

# A sub with ONE reading must answer EVERY context from it -- a scalar
# callsite falls back to the single value rather than to undef.
#
# No graph in this fixture is that shape any more: `return @a` flattens like
# any other list return and carries a Count as its scalar face, so all three
# subs have two readings. The fallback is exercised against a SYNTHETIC
# single-input Return instead, because the branch still exists in the
# consumer and a fixture that cannot reach it leaves it untested.
subtest 'a single-reading callee answers every context' => sub {
    my $agg = $graphs->{'main::agg'} or die 'no agg graph', "\n";
    my ($ret) = grep {
        blessed($_) && $_->can('operation') && $_->operation eq 'Return'
    } $agg->returns->@*;
    ok($ret, 'agg has a Return') or return;

    # agg DOES have a scalar face now -- `my $s = agg()` is 3, the count.
    ok(defined $ret->scalar_value,
        'agg has a scalar face (return @a flattens; its scalar reading is the count)');

    # The single-reading fallback, exercised directly. A Return carrying one
    # input answers scalar/list/void from that one value.
    my $single = Chalk::IR::Node::Return->new(
        id     => 'test-single-return',
        inputs => [ $ret->value ],
    );
    ok(!defined $single->scalar_value, 'a one-input Return has NO scalar face');
    for my $want (qw(scalar list void)) {
        is(Chalk::IR::Analysis::return_reading_for_want($single, $want),
            $ret->value,
            "a single-reading Return in $want context falls back to its one value");
    }
};

# An UNDEF want is a real state, not missing data: perl leaves the context
# slot empty for a call in last-operand position, whose context arrives at
# runtime from the caller's frame. The list reading is the sound default --
# it carries all N values, so nothing is lost that a later collapse needs.
subtest 'an absent want is not a scalar want' => sub {
    my $lit = $graphs->{'main::lit'} or die 'no lit graph', "\n";
    my ($ret) = grep {
        blessed($_) && $_->can('operation') && $_->operation eq 'Return'
    } $lit->returns->@*;
    ok($ret, 'lit has a Return') or return;

    is(Chalk::IR::Analysis::return_reading_for_want($ret, undef), $ret->value,
        'an undef want takes the LIST reading, not the scalar face');
    isnt(Chalk::IR::Analysis::return_reading_for_want($ret, undef),
         $ret->scalar_value,
        'and specifically not the scalar face');
};

done_testing;
