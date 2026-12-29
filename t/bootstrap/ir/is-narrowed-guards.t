# ABOUTME: Pins that the loader's "already decided" guards test COMMITMENT, not defined-ness.
# ABOUTME: `Unknown` in the field means undecided, so a guard must not treat it as an answer.

use 5.42.0;
use lib 't/lib';
use Test::Chalk;

use Chalk::IR::Loader;
use Chalk::IR::Analysis::Types;

# THE DISTINCTION. Nine sites in the loader ask "has this node already been
# assigned a representation?" and skip their work when the answer is yes. They
# spell that question `defined $node->stamp`.
#
# That spelling is wrong for `Unknown`, which is how B::SoN says "I could not
# type this": a `defined`
# guard reads it as "already decided" and skips, which turns an admission of
# ignorance into a committed answer. Measured consequence: the OOB->Slot fix
# at :1459 stops firing and corpus R9 miscompiles (an out-of-bounds read must
# print `Undef:`, not payload 0).
#
# So the guards must ask about COMMITMENT, not defined-ness. That is
# _is_narrowed.
#
# This file pins the predicate itself. It is deliberately NOT a test of any one
# of the nine call sites: the sites are all the same question, and pinning the
# question once is what makes converting them mechanical.

subtest '_is_narrowed separates committed from undecided' => sub {
    my $narrowed = sub ($name) { Chalk::IR::Analysis::Types::_is_narrowed( defined $name ? Chalk::MOP::Type->named($name) : undef ) };

    ok !$narrowed->(undef), 'undef is not narrowed -- nothing was decided';
    ok !$narrowed->('Unknown'),
        'Unknown is not narrowed -- the producer decided it could not decide';

    ok $narrowed->($_), "$_ is narrowed" for qw(Int Num Str Boolean Undef Object);


    # The two names 3b widens the seed to admit. They are commitments too:
    # once ArrayRef lands in the field, a later pass must not overwrite it.
    ok $narrowed->($_), "$_ is narrowed" for qw(ArrayRef HashRef);
};

subtest 'the predicate is what the nine guards actually call' => sub {
    # A guard that still spells the question `defined ...->stamp` is
    # one that will misread `Unknown` the moment 3b lands. Sweep for the old
    # spelling so a reintroduced one fails HERE, with this explanation,
    # rather than as a silent miscompile after the gate is removed.
    # EACH file. The guards moved to Analysis.pm when the inference passes
    # left the loader, but the loader still decodes stamps off the wire and
    # could regrow one. Either file gaining a bare `defined ->stamp`
    # is the regression this sweeps for.
    for my $path (qw(
        lib/Chalk/IR/Analysis/Types.pm
        lib/Chalk/IR/Analysis/Calls.pm
        lib/Chalk/IR/Loader.pm
    )) {
        open my $fh, '<', $path or die "cannot read $path: $!";
        my @stale;
        while (my $line = <$fh>) {
            next if $line =~ /^\s*#/;                # comments explain, not guard
            next unless $line =~ /->stamp\b/;
            next unless $line =~ /\bdefined\b/;
            # _is_narrowed itself is the one place the old spelling is correct.
            next if $line =~ /sub _is_narrowed/;

            # AN ABSENCE CHECK IS NOT A GUARD, and conflating them is the
            # same mistake this file exists to prevent, one level up.
            #
            # The rule here is about GUARDS: code using defined-ness to mean
            # "already decided", where `Unknown` is wrongly read as committed.
            # Those must call `_is_narrowed`.
            #
            # Two sites legitimately ask about ABSENCE itself, and for them
            # `defined` is the only correct question -- `_is_narrowed` answers
            # false for `Unknown` too and would report a legitimately-typed
            # node as untyped:
            #
            #   _assert_value_nodes_are_typed  the invariant: which Value
            #                                  nodes have NO stamp at all
            #   _stamp_is_absent               has inference REACHED this node
            #
            # Named explicitly rather than matched by shape: a pattern loose
            # enough to cover both would also swallow a real guard, and this
            # file's whole value is that it does not.
            next if index($line, q{next if defined $node->stamp;}) >= 0;
            next if index($line, q{return !defined $node->stamp;}) >= 0;
            push @stale, "$.: " . ($line =~ s/^\s+|\s+$//gr);
        }
        close $fh;

        is_deeply \@stale, [],
            "no guard tests defined-ness of a representation in $path"
            or diag(
                "These sites ask `defined ->stamp`, which reads Unknown\n"
              . "as a committed answer. Use _is_narrowed(\$node->stamp)."
            );
    }
};

done_testing;
