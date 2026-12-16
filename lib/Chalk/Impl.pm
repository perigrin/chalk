# ABOUTME: Perl facts the lowering asks about special containers: the modules built into chalk, %INC's
# ABOUTME: keys, when perl may warn. The Impl classes themselves are chalk's runtime (tools/build-impl-runtime.pl).
use 5.42.0;
use utf8;

package Chalk::Impl;

# (THE IMPL CLASSES in lib/Chalk/Impl are compiled once, into chalk's runtime
# -- Runtime/Impl.ll -- never per program: the program's wire names a
# container's metaclass, and nothing else of it.)

# THE MODULES BUILT INTO CHALK (perigrin: strict and warnings are built into
# the system): a use or a require of one always succeeds, loads no file, and
# enters it in the module registry (%INC's metaobject).
my %BUILT_IN = map { ( $_ => 1 ) } qw(strict.pm warnings.pm);

# THE MODULES WHOSE FILES LOAD NO OTHER (perl's pragmas strict, warnings,
# utf8, feature): a program that loads only these has an %INC chalk knows
# whole -- perl starts with it empty.
my %LOADS_NO_OTHER = map { ( $_ => 1 ) } qw(strict.pm warnings.pm utf8.pm feature.pm);

# loads_no_other($name) -> true for a module whose file loads no other.
sub loads_no_other ($name) { return $LOADS_NO_OTHER{ inc_key($name) } ? 1 : 0 }

# inc_key($name) -> %INC's key for a module named either way (Foo::Bar or
# Foo/Bar.pm); a file by its path (t/test.pl) as it is.
sub inc_key ($name) { return $name =~ m{[./]} ? $name : join( '/', split /::/, $name ) . '.pm' }

# is_built_in($name) -> true for a module built into chalk.
sub is_built_in ($name) { return $BUILT_IN{ inc_key($name) } ? 1 : 0 }

# perl_may_warn($nodes) -> why perl may raise warnings of its own in the
# program loaded last (whose nodes, all of them, are given), or undef: a
# `use warnings`, a `use VERSION` of 5.35 or later, $^W, a module B::SoN
# followed (its own code may turn them on). Chalk raises none of perl's own
# warnings, so a __WARN__ handler there would miss calls perl makes.
#
# perl's warning switches are B::SoN's `dowarn`: -X turns every warning off
# (`use warnings` too), -W every one on (`no warnings` too), -w (or a
# compile-time $^W) those no `use warnings` decides. A wire that does not say
# them is refused by name.
#
# Where warnings may be on but every handler the program can store in
# $SIG{__WARN__} does nothing, stored before anything else runs
# (warn_handlers_do_nothing), whether perl calls one changes nothing: undef.
# $root is the main program's Return.
sub perl_may_warn ($root, @nodes) {
    my $why = warnings_may_be_on(@nodes) // return undef;
    return undef if $Chalk::IR::Serialize::JSON::DOWARN && warn_handlers_do_nothing($root, @nodes);
    return $why;
}

# warnings_may_be_on(@nodes) -> why perl's own warnings may be on somewhere in
# the program (see perl_may_warn), or undef: whether or not a handler takes them.
sub warnings_may_be_on (@nodes) {
    my $sw = $Chalk::IR::Serialize::JSON::DOWARN
        // return "the wire does not say perl's warning switches (-w, -W, -X)";
    return undef if $sw->{all_off};
    return $sw->{all_on} ? '-W'
        : $Chalk::IR::Serialize::JSON::USED_MODULES{warnings} ? 'use warnings'
        : ( grep { $_ >= 5.035 } keys %Chalk::IR::Serialize::JSON::USED_VERSIONS ) ? 'a use VERSION of 5.35 or later'
        : %Chalk::IR::Serialize::JSON::FOLLOWED ? 'a module compiled in'
        : $sw->{on} ? '-w or $^W'
        : ( grep { $_->operation eq 'EntryDef' && ( $_->symbol // '' ) eq "\cW" } @nodes ) ? '$^W'
        : undef;
}

# warn_handlers_do_nothing($root, @nodes) -> true where every handler the
# program (main's Return, and all of its nodes) can put in $SIG{__WARN__} is a
# sub whose body does nothing (`sub { }`): each use of %SIG is an element of a
# constant key, and each store into `__WARN__` -- a `local` puts back what was
# there -- is of such a sub, AND IS THE FIRST THING THE PROGRAM DOES (main's
# control chain starts with it; no BEGIN or END block runs code): perl's own
# warning before the store goes to STDERR, where chalk writes none. Anything
# else (a store after another effect or in a sub, another key's name made at
# run time, %SIG read or referred to whole, a handler with a body, a module
# compiled in that may set one where the wire does not show) is no proof:
# false.
sub warn_handlers_do_nothing ($root, @nodes) {
    return 0 if %Chalk::IR::Serialize::JSON::FOLLOWED;
    return 0 if @Chalk::IR::Serialize::JSON::PHASE_GRAPHS;
    require Chalk::IR::Graph;
    my @start = grep { $_->operation eq 'Start' } Chalk::IR::Graph::own_nodes($root);
    return 0 unless @start == 1;
    my $start = $start[0];
    my %empty_op = map { ( $_ => 1 ) } qw(Start Return Constant MemStart);
    my $does_nothing = sub ($v) {
        return 0 unless blessed($v) && $v->operation eq 'AnonSub' && !grep { blessed($_) } $v->inputs->@*;
        my $sub = $v->sub;
        return 0 unless blessed($sub) && $sub->can('graph') && $sub->graph;
        # an ArrayLiteral of nothing is the bare-return face `sub { }` returns
        return !grep {
            !$empty_op{ $_->operation }
                && !( $_->operation eq 'ArrayLiteral' && !grep { blessed($_) } $_->inputs->@* )
        } $sub->graph->component;
    };
    for my $sig (grep { $_->operation eq 'EntryDef' && ( $_->metaobject_class // '' ) eq 'Chalk::Impl::SIG' } @nodes) {
        for my $el (grep { blessed($_) } ( $sig->consumers // [] )->@*) {
            my ($h, $k) = $el->inputs->@*;
            return 0 unless $el->operation eq 'Subscript' && refaddr($h) == refaddr($sig)
                && blessed($k) && $k->operation eq 'Constant' && defined $k->value;
            next unless $k->value eq '__WARN__';
            for my $u (grep { blessed($_) } ( $el->consumers // [] )->@*) {
                my ($t, $v) = $u->inputs->@*;
                next if $u->operation eq 'Assign' && refaddr($t) == refaddr($el) && $does_nothing->($v)
                    && blessed( $u->control_in ) && refaddr( $u->control_in ) == refaddr($start);
                return 0;
            }
        }
    }
    return 1;
}

1;
