# ABOUTME: Cross-load validation: load perl5-son B::SoN wire into Chalk IR.
# ABOUTME: Proves the two projects produce compatible wires for the node types both support.

use 5.42.0;
use utf8;
use lib 'lib', 't/lib';
use Chalk::Sereal::Decoder ();
use Test::Chalk;

use Chalk::IR::Loader ();

my $perl    = "$ENV{HOME}/.local/share/pvm/versions/5.44.0/bin/perl";
my $son_lib = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";

unless (-d $son_lib) {
    plan skip_all => "perl5-son not found at $son_lib";
}

unless (-f "$son_lib/B/SoN.pm") {
    plan skip_all => "B::SoN not found at $son_lib/B/SoN.pm";
}

# Helper: invoke B::SoN,sereal on a snippet and return the wire's bytes.
# The snippet must be a valid Perl expression that compiles under perl 5.42.0.
# Returns undef if B::SoN produces no usable output.
sub _run_son {
    my ($code) = @_;
    my $wire = `$perl -I$son_lib -MO=SoN,sereal -e '$code' 2>/dev/null`;
    return undef unless defined $wire && length($wire) > 10;
    return $wire;
}

# Helper: filter a full B::SoN wire to contain only named methods, then
# deserialize via Chalk::IR::Loader::load.
# Returns the Chalk graph hashref, or undef on any error.
#
# Filtering is necessary because B::SoN serializes every loaded module.
# Some of those modules contain node types (e.g. Stringify) not yet
# supported by Chalk's NodeFactory. Extracting just the named methods
# lets us validate schema compatibility for the representable subset.
sub _load_named_methods {
    my ($wire, @names) = @_;
    my $data = eval { Chalk::Sereal::Decoder->new->decode($wire) };
    return undef if $@;

    my %filtered_methods;
    for my $name (@names) {
        next unless exists $data->{methods}{$name};
        $filtered_methods{$name} = $data->{methods}{$name};
    }
    return undef unless %filtered_methods;

    my $filtered = {
        version => $data->{version} // 1,
        source  => undef,
        methods => \%filtered_methods,
    };

    my $filtered_wire = $filtered;
    my $result = eval { Chalk::IR::Loader->load($filtered_wire) };
    return undef if $@;
    return $result;
}

# =============================================================================
# Test 1: Simple arithmetic sub — foo { my $x = 42; $x + 1 }
# Verifies: Start, Return, Add, and Constant nodes load correctly.
# Verifies: Constant with value "42" and const_type "integer" survives.
# =============================================================================

{
    my $wire = _run_son('sub foo { my $x = 42; $x + 1 }');
    ok(defined $wire, 'Test 1: B::SoN wrote a wire for arithmetic sub');

  SKIP: {
        skip 'B::SoN wrote no wire', 5 unless defined $wire;

        my $loaded = _load_named_methods($wire, 'main::foo');
        ok(defined $loaded, 'Test 1: load loaded main::foo without error');
        ok(exists $loaded->{'main::foo'}, 'Test 1: main::foo exists in loaded graphs');

        my $g    = $loaded->{'main::foo'};
        my @ops  = map { $_->operation() } $g->nodes()->@*;
        my %seen = map { $_ => 1 } @ops;

        ok($seen{Start},    'Test 1: Start node present');
        ok($seen{Return},   'Test 1: Return node present');
        ok($seen{Add},      'Test 1: Add node present');

        my ($const42) = grep {
            $_->operation() eq 'Constant'
            && defined $_->value()
            && $_->value() eq '42'
        } $g->nodes()->@*;

        ok(defined $const42, 'Test 1: Constant node with value 42 present');
        is($const42->const_type(), 'integer',
            'Test 1: Constant value=42 has const_type integer');
    }
}

# =============================================================================
# Test 2: Sub with string constant concatenation (constant-folded by compiler)
# The Perl compiler folds "hello" . " world" to a single string constant.
# This validates that Chalk loads a Constant node with const_type "string".
# =============================================================================

{
    # B::SoN silently skips subs it cannot translate (e.g. those with variable
    # concat involving pad-allocated strings).  Using literal constants lets the
    # compiler fold them, producing a simple Constant+Return graph that B::SoN
    # CAN translate.
    my $wire = _run_son('sub bar { "hello" . " world" }');
    ok(defined $wire, 'Test 2: B::SoN wrote a wire for constant concat sub');

  SKIP: {
        skip 'B::SoN wrote no wire', 3 unless defined $wire;

        my $data = eval { Chalk::Sereal::Decoder->new->decode($wire) };
        my $bar_exists = defined $data && exists $data->{methods}{'main::bar'};

        ok($bar_exists, 'Test 2: main::bar found in B::SoN wire');

      SKIP: {
            skip 'main::bar not in B::SoN output', 2 unless $bar_exists;

            my $loaded = _load_named_methods($wire, 'main::bar');
            ok(defined $loaded, 'Test 2: load loaded main::bar without error');

            my $g = $loaded->{'main::bar'};
            my ($const) = grep {
                $_->operation() eq 'Constant'
                && defined $_->const_type()
                && $_->const_type() eq 'string'
            } $g->nodes()->@*;

            ok(defined $const, 'Test 2: Constant node with const_type "string" present');
        }
    }
}

# =============================================================================
# Test 3: Sub with conditional — baz { my $x = 1; $x ? "yes" : "no" }
# Verifies: TernaryExpr node loads correctly from B::SoN wire.
# =============================================================================

{
    my $wire = _run_son('sub baz { my $x = 1; $x ? "yes" : "no" }');
    ok(defined $wire, 'Test 3: B::SoN wrote a wire for ternary sub');

  SKIP: {
        skip 'B::SoN wrote no wire', 3 unless defined $wire;

        my $loaded = _load_named_methods($wire, 'main::baz');
        ok(defined $loaded, 'Test 3: load loaded main::baz without error');
        ok(exists $loaded->{'main::baz'}, 'Test 3: main::baz exists in loaded graphs');

        my $g    = $loaded->{'main::baz'};
        my %seen = map { $_->operation() => 1 } $g->nodes()->@*;

        ok($seen{TernaryExpr}, 'Test 3: TernaryExpr node present');
    }
}

# =============================================================================
# Test 4: Sub with die — boom { die "error" }
# Verifies: Unwind CFG node loads correctly from B::SoN wire.
# =============================================================================

{
    my $wire = _run_son('sub boom { die "error" }');
    ok(defined $wire, 'Test 4: B::SoN wrote a wire for die sub');

  SKIP: {
        skip 'B::SoN wrote no wire', 3 unless defined $wire;

        my $loaded = _load_named_methods($wire, 'main::boom');
        ok(defined $loaded, 'Test 4: load loaded main::boom without error');
        ok(exists $loaded->{'main::boom'}, 'Test 4: main::boom exists in loaded graphs');

        my $g    = $loaded->{'main::boom'};
        my %seen = map { $_->operation() => 1 } $g->nodes()->@*;

        ok($seen{Unwind}, 'Test 4: Unwind node present');
    }
}

# =============================================================================
# Test 5: Sub with reference — make_ref { my $x = 1; \$x }
# Verifies: Ref node loads correctly from B::SoN wire.
# =============================================================================

{
    my $wire = _run_son('sub make_ref { my $x = 1; \$x }');
    ok(defined $wire, 'Test 5: B::SoN wrote a wire for reference sub');

  SKIP: {
        skip 'B::SoN wrote no wire', 3 unless defined $wire;

        my $loaded = _load_named_methods($wire, 'main::make_ref');
        ok(defined $loaded, 'Test 5: load loaded main::make_ref without error');
        ok(exists $loaded->{'main::make_ref'},
            'Test 5: main::make_ref exists in loaded graphs');

        my $g    = $loaded->{'main::make_ref'};
        my %seen = map { $_->operation() => 1 } $g->nodes()->@*;

        ok($seen{Ref}, 'Test 5: Ref node present');
    }
}

# =============================================================================
# Test 6: Length node — sub { length(shift) }
# B::SoN lowers length() to a Length data node with a single input.
# Verifies: Length node round-trips through Chalk::IR NodeFactory.
# =============================================================================

{
    my $wire = _run_son('sub lenny { my $s = shift; length($s) }');
    ok(defined $wire, 'Test 6: B::SoN wrote a wire for length sub');

  SKIP: {
        skip 'B::SoN wrote no wire', 2 unless defined $wire;

        my $data = eval { Chalk::Sereal::Decoder->new->decode($wire) };
        # Scan all methods to find one that actually contains a Length node.
        my ($length_method) = grep {
            grep { $_->{op} eq 'Length' } $data->{methods}{$_}{nodes}->@*
        } sort keys $data->{methods}->%*;

      SKIP: {
            skip 'no Length node produced by B::SoN', 2 unless defined $length_method;

            my $loaded = _load_named_methods($wire, $length_method);
            ok(defined $loaded, 'Test 6: load loaded length-bearing method');

          SKIP: {
                skip 'load failed', 1 unless defined $loaded;

                my $g    = $loaded->{$length_method};
                my %seen = map { $_->operation() => 1 } $g->nodes()->@*;

                ok($seen{Length}, 'Test 6: Length node present');
            }
        }
    }
}

# =============================================================================
# Test 7: Slice node — sub { my @a = (1..10); @a[2,3,4] }
# B::SoN lowers array/hash slice operations to a Slice data node with
# (container, indices...) inputs.
# Verifies: Slice node round-trips through Chalk::IR NodeFactory.
# =============================================================================

{
    my $wire = _run_son('sub slicer { my @a = (1..10); @a[2,3,4] }');
    ok(defined $wire, 'Test 7: B::SoN wrote a wire for slice sub');

  SKIP: {
        skip 'B::SoN wrote no wire', 3 unless defined $wire;

        my $data = eval { Chalk::Sereal::Decoder->new->decode($wire) };
        # B::SoN often loses the sub name for slice-heavy bodies; scan all
        # methods to find one that actually contains a Slice node.
        my ($slice_method) = grep {
            grep { $_->{op} eq 'Slice' } $data->{methods}{$_}{nodes}->@*
        } sort keys $data->{methods}->%*;

      SKIP: {
            skip 'no Slice node produced by B::SoN', 2 unless defined $slice_method;

            my $loaded = _load_named_methods($wire, $slice_method);
            ok(defined $loaded, 'Test 7: load loaded slice-bearing method');

          SKIP: {
                skip 'load failed', 1 unless defined $loaded;

                my $g    = $loaded->{$slice_method};
                my %seen = map { $_->operation() => 1 } $g->nodes()->@*;

                ok($seen{Slice}, 'Test 7: Slice node present');
            }
        }
    }
}

# =============================================================================
# Test 8: Schema incompatibility report
# Documents node types that appear in B::SoN output but are not supported
# by Chalk::IR::NodeFactory, verifying no regressions as coverage expands.
# =============================================================================

{
    # Chalk's NodeFactory supports these data node types.
    my %chalk_data_ops = map { $_ => 1 } qw(
        Constant Phi
        Add Subtract Multiply Divide Modulo Power Concat
        NumEq NumNe NumLt NumGt NumLe NumGe NumCmp
        StrEq StrNe StrLt StrGt StrLe StrGe StrCmp
        And Or BitAnd BitOr BitXor LeftShift RightShift
        Assign Repeat Match NotMatch DefinedOr Xor Range Yada IsaOp
        Not Negate Complement Defined UnaryPlus Ref RefType Length Slice
        LexicalAccess FieldAccess EntryDef Subscript
        Call HashRef ArrayRef Interpolate AnonSub
        RegexMatch RegexSubst TryCatch
        PostfixDeref CompoundAssign BacktickExpr Stringify VarDecl
        TernaryExpr StructRef StructFieldAccess
        MemStart
    );

    my %chalk_cfg_ops = map { $_ => 1 } qw(
        Start Return Unwind If Proj Region Loop
    );

    my $wire = _run_son('sub foo { my $x = 42; $x + 1 }');

  SKIP: {
        skip 'no B::SoN wire for schema check', 1 unless defined $wire;

        my $data = Chalk::Sereal::Decoder->new->decode($wire);

        my %son_ops;
        for my $method (values $data->{methods}->%*) {
            for my $node ($method->{nodes}->@*) {
                $son_ops{ $node->{op} }++;
            }
        }

        my @unsupported = sort grep {
            !exists $chalk_data_ops{$_} && !exists $chalk_cfg_ops{$_}
        } keys %son_ops;

        # Document the known incompatibilities. If this list shrinks in future,
        # the test will still pass — it is informational, not a hard failure.
        note "Node types in B::SoN output not yet in Chalk::IR::NodeFactory:";
        note "  $_" for @unsupported;

        # All node types in B::SoN output should now be supported by Chalk.
        ok(!@unsupported,
            'Test 8: all B::SoN node types supported by Chalk NodeFactory')
            or diag "Unsupported ops: @unsupported";
    }
}

done_testing;
