# ABOUTME: Progressive validation test tracking bootstrap compiler progress across phases.
# ABOUTME: Tests each phase independently to identify exactly where implementation is complete.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;

# Phase 0: Data model and infrastructure
{
    # Test that core classes load
    use Chalk::Grammar::Rule; pass('use Chalk::Grammar::Rule;');
    use Chalk::Grammar::Symbol; pass('use Chalk::Grammar::Symbol;');
    use Chalk::Grammar::BNF; pass('use Chalk::Grammar::BNF;');

    # Test that BNF grammar loads
    my $grammar = Chalk::Grammar::BNF::grammar();
    isa_ok($grammar, 'ARRAY', 'BNF::grammar() returns arrayref');
    is(scalar($grammar->@*), 10, 'BNF meta-grammar has 10 rules');
    isa_ok($grammar->[0], 'Chalk::Grammar::Rule', 'first element is Rule object');
}

# Phase 1a: Earley parser with Boolean semiring
{
    use Chalk::Bootstrap::Earley; pass('use Chalk::Bootstrap::Earley;');
    use Chalk::Bootstrap::Semiring::Boolean; pass('use Chalk::Bootstrap::Semiring::Boolean;');

    # Build simple grammar: Start ::= /[A-Z]+/
    my $grammar = [
        TestRule->new(
            name => 'Start',
            expressions => [
                [ TestSymbol->new(type => 'terminal', value => '[A-Z]+') ]
            ],
        ),
    ];

    my $semiring = Chalk::Bootstrap::Semiring::Boolean->new();
    my $parser = Chalk::Bootstrap::Earley->new(
        grammar => $grammar,
        semiring => $semiring,
    );

    ok($parser->parse('ABC'), 'Phase 1a: Boolean parser accepts valid input');
    ok(!$parser->parse('abc'), 'Phase 1a: Boolean parser rejects invalid input');
}

# Phase 2a: IR nodes can be constructed manually
{
    use Chalk::IR::NodeFactory; pass('use Chalk::IR::NodeFactory;');
    use Chalk::IR::Node::Constant; pass('use Chalk::IR::Node::Constant;');

    my $factory = Chalk::IR::NodeFactory->new();

    my $const = $factory->make('Constant', const_type => 'string', value => 'test_value');
    isa_ok($const, 'Chalk::IR::Node::Constant', 'Phase 2a: Can create Constant node');
    is($const->value(), 'test_value', 'Phase 2a: Constant node holds value');
}

# Phase 2b: Semantic actions produce correct IR
{
    use Chalk::Bootstrap::Semiring::FilterComposite; pass('use Chalk::Bootstrap::Semiring::FilterComposite;');
    use Chalk::Bootstrap::Semiring::SemanticAction; pass('use Chalk::Bootstrap::Semiring::SemanticAction;');
    use Chalk::Grammar::BNF::Actions; pass('use Chalk::Grammar::BNF::Actions;');
    use Chalk::Bootstrap::Context; pass('use Chalk::Bootstrap::Context;');

    # Test calling semantic action directly with constructed Context
    my $actions = Chalk::Grammar::BNF::Actions->new();
    my $ctx = Chalk::Bootstrap::Context->new(
        focus => 'TestIdentifier',
        children => [],
        position => 0,
        rule => 'Identifier',
    );

    my $result = $actions->Identifier($ctx);
    isa_ok($result, 'Chalk::IR::Node::Constant', 'Phase 2b: Identifier returns IR node');
    is($result->value(), 'TestIdentifier', 'Phase 2b: action preserves identifier value');

    # Test parser with composite semiring extracts semantic value
    my $grammar = [
        TestRule->new(
            name => 'Start',
            expressions => [
                [ TestSymbol->new(type => 'terminal', value => '[A-Z]+') ]
            ],
        ),
    ];

    my $bool_sr = Chalk::Bootstrap::Semiring::Boolean->new();
    my $sem_sr = Chalk::Bootstrap::Semiring::SemanticAction->new();
    my $comp_sr = Chalk::Bootstrap::Semiring::FilterComposite->new(
        semirings => [$bool_sr, $sem_sr],
    );

    my $parser = Chalk::Bootstrap::Earley->new(
        grammar => $grammar,
        semiring => $comp_sr,
    );

    my $value = $parser->parse_value('ABC');
    ok(defined($value), 'Phase 2b: parse_value() returns defined value for valid input');

    if (defined $value) {
        # `parse_value` returns the RAW SEMIRING VALUE (Earley.pm:1109), so the
        # shape is whatever the semiring in use produces -- here a Context.
        #
        # This block asserted `ref($value) eq 'ARRAY'` and destructured a
        # [$boolean, $context] pair. That was the composite semiring's old
        # tuple shape; the value is now the Context itself, and the test had
        # been failing on a convention the code left behind. Asserting the
        # contract instead of a past encoding of it.
        isa_ok($value, 'Chalk::Bootstrap::Context',
            'Phase 2b: parse_value returns the semiring value (a Context)');
        can_ok($value, 'extract');
        # Deliberately NOT asserting extract() is truthy: the focus is undef
        # when the grammar carries no semantic action, which is the case here.
        # An earlier draft of this fix asserted it and failed -- inventing a
        # requirement instead of checking one.
    }
}

# Phase 3: Code generation
{
    use lib 't/bootstrap/lib';
    use TestPipeline qw(full_pipeline optimized_pipeline bnf_text grammars_match);
    use Chalk::Bootstrap::Desugar;
    use Chalk::Bootstrap::BNF::Target::Perl;

    my $ir = full_pipeline();
    ok(defined $ir, 'Phase 3: BNF meta-grammar parses');
    is(scalar($ir->@*), 10, 'Phase 3: IR contains 10 rules');

    # Generate Perl code
    my $target = Chalk::Bootstrap::BNF::Target::Perl->new();
    my $generated = $target->generate($ir);
    ok(defined $generated, 'Phase 3: code generation produces output');

    # Eval the generated code
    eval $generated;
    is($@, '', 'Phase 3: generated code evals without error');

    # Compare generated grammar to hand-written grammar
    my $gen_grammar = Chalk::Grammar::BNF::Generated::grammar();
    my $ref_grammar = Chalk::Grammar::BNF::grammar();

    is(scalar($gen_grammar->@*), scalar($ref_grammar->@*),
        'Phase 3: same number of rules');

    ok(grammars_match($gen_grammar, $ref_grammar),
        'Phase 3: generated grammar structurally matches hand-written grammar');

    # Build parser from generated grammar and verify it accepts/rejects same inputs
    my $gen_desugared = Chalk::Bootstrap::Desugar::desugar_grammar($gen_grammar);
    my $gen_bool_sr = Chalk::Bootstrap::Semiring::Boolean->new();
    my $gen_parser = Chalk::Bootstrap::Earley->new(
        grammar  => $gen_desugared,
        semiring => $gen_bool_sr,
    );

    # Test inputs that the hand-written parser accepts
    ok($gen_parser->parse("Identifier ::= /[A-Za-z]+/ ;"),
        'Phase 3: generated parser accepts simple rule');
    ok($gen_parser->parse("Atom ::= Identifier | InlineRegex ;"),
        'Phase 3: generated parser accepts rule with alternatives');

    # Test inputs that should be rejected
    ok(!$gen_parser->parse("not valid BNF"),
        'Phase 3: generated parser rejects invalid input');
}

# Phase 4: Optimizer preserves correctness
{
    use Chalk::Bootstrap::Optimizer;
    use Chalk::IR::NodeFactory;

    my $ir = optimized_pipeline();
    ok(defined $ir, 'Phase 4: optimized pipeline produces IR');
    is(scalar($ir->@*), 10, 'Phase 4: optimized IR contains 10 rules');

    # Generate Perl code from optimized IR
    my $target = Chalk::Bootstrap::BNF::Target::Perl->new();
    my $generated = $target->generate($ir);
    ok(defined $generated, 'Phase 4: optimized code generation produces output');

    # Use a distinct class name to avoid collision with Phase 3's eval
    my $opt_generated = $generated;
    $opt_generated =~ s/Chalk::Grammar::BNF::Generated/Chalk::Grammar::BNF::Optimized/g;
    eval $opt_generated;
    is($@, '', 'Phase 4: optimized generated code evals without error');

    # Structural comparison with hand-written grammar
    my $gen_grammar = Chalk::Grammar::BNF::Optimized::grammar();
    my $ref_grammar = Chalk::Grammar::BNF::grammar();

    is(scalar($gen_grammar->@*), scalar($ref_grammar->@*),
        'Phase 4: same number of rules after optimization');
    ok(grammars_match($gen_grammar, $ref_grammar),
        'Phase 4: optimized grammar structurally matches hand-written grammar');
}

# Helper test classes
package TestSymbol {
    use 5.42.0;
    use experimental 'class';

    class TestSymbol {
        field $type :param :reader;
        field $value :param :reader;

        method is_reference() {
            return $type eq 'reference';
        }

        method is_terminal() {
            return $type eq 'terminal';
        }

        method is_quantified() {
            return false;
        }

        method goto_key() {
            return ($type eq 'reference' ? 'n:' : 't:') . $value;
        }
    }
}

package TestRule {
    use 5.42.0;
    use experimental 'class';

    class TestRule {
        field $name :param :reader;
        field $expressions :param :reader;
    }
}

done_testing();
