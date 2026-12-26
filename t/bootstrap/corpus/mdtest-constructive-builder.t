# ABOUTME: TDD tests for the constructive ir-block graph builder (build_graph_from_ir).
# ABOUTME: Proves that named-SSA ir blocks build real SoN graphs without external graph_for builders.
use 5.42.0;
use utf8;

use lib 'lib', 't/lib';
use Test::Chalk;

use Chalk::IR::Graph::TypedInvariant;
use Chalk::CodeGen::Harness::MdtestCorpus;
use Chalk::CodeGen::Harness::LLVMDriver;

use Chalk::CodeGen::Harness::LLI;
my $LLI = Chalk::CodeGen::Harness::LLI->lli;

# ---------------------------------------------------------------------------
# Unit tests for build_graph_from_ir
# ---------------------------------------------------------------------------

# Test 1: arith-add block builds a real graph (no external builder)
{
    my $ir_block = <<'END_IR';
%c1  = Constant(1) :Int
%c2  = Constant(2) :Int
%add = Add(%c1, %c2) :Int
return %add
L: GREEN
END_IR

    my $return_node = Chalk::CodeGen::Harness::MdtestCorpus->build_graph_from_ir($ir_block);
    ok(defined $return_node, 'arith-add block returns a defined Return node');
    isa_ok($return_node, 'Chalk::IR::Node::Return',
        'arith-add block returns a Return node');

    # The input to Return is the Add node
    my $inputs = $return_node->inputs;
    ok(defined $inputs && scalar(@$inputs) > 0, 'Return has inputs');
    my $val = $inputs->[0];
    isa_ok($val, 'Chalk::IR::Node::Add', 'Return input is an Add node');
    is($val->stamp_name, 'Int', 'Add node has Int representation');

    # Add's inputs are Int constants
    my $add_inputs = $val->inputs;
    is($add_inputs->[0]->value, '1', 'first constant is 1');
    is($add_inputs->[1]->value, '2', 'second constant is 2');
    is($add_inputs->[0]->stamp_name, 'Int', 'constant 1 has Int repr');
    is($add_inputs->[1]->stamp_name, 'Int', 'constant 2 has Int repr');
}

# Test 2: arith-div block builds a graph with Coerce nodes
{
    my $ir_block = <<'END_IR';
%c3  = Constant(3) :Int
%c4  = Constant(4) :Int
%d3  = Coerce(%c3 : Int -> Num) :Num
%d4  = Coerce(%c4 : Int -> Num) :Num
%div = Divide(%d3, %d4) :Num
return %div
L: GREEN
END_IR

    my $return_node = Chalk::CodeGen::Harness::MdtestCorpus->build_graph_from_ir($ir_block);
    ok(defined $return_node, 'arith-div block returns a defined Return node');

    my $div = $return_node->inputs->[0];
    isa_ok($div, 'Chalk::IR::Node::Divide', 'Return input is a Divide node');
    is($div->stamp_name, 'Num', 'Divide node has Num representation');

    my $div_inputs = $div->inputs;
    isa_ok($div_inputs->[0], 'Chalk::IR::Node::Coerce', 'first Divide input is Coerce');
    isa_ok($div_inputs->[1], 'Chalk::IR::Node::Coerce', 'second Divide input is Coerce');
    is($div_inputs->[0]->from_repr, 'Int', 'first Coerce from Int');
    is($div_inputs->[0]->to_repr,   'Num', 'first Coerce to Num');
    is($div_inputs->[0]->stamp_name, 'Num', 'first Coerce has Num repr');
}

# Test 3: pure-GAP block (only L: GAP line) returns undef
{
    my $ir_block = <<'END_IR';
L: GAP(&& returns an operand not a bool; needs If+Phi short-circuit)
END_IR

    my $return_node = Chalk::CodeGen::Harness::MdtestCorpus->build_graph_from_ir($ir_block);
    ok(!defined $return_node, 'pure-GAP block returns undef');
}

# Test 4: arith-add graph passes the TypedInvariant
{
    my $ir_block = <<'END_IR';
%c1  = Constant(1) :Int
%c2  = Constant(2) :Int
%add = Add(%c1, %c2) :Int
return %add
L: GREEN
END_IR

    my $return_node = Chalk::CodeGen::Harness::MdtestCorpus->build_graph_from_ir($ir_block);
    my $val   = $return_node->inputs->[0];
    my @nodes = ($return_node->inputs->[0],
                 $return_node->inputs->[0]->inputs->@*);
    my $inv = Chalk::IR::Graph::TypedInvariant->check_nodes(\@nodes);
    ok($inv->{ok}, 'arith-add built graph passes TypedInvariant');
    is(scalar(@{ $inv->{violations} }), 0, 'no violations');
}

# Test 5: arith-add graph lowers via LLVMDriver and produces 3
{
    # A PROGRAM: the graph prints its own result, so what lli emits is stdout,
    # not a type-tagged return value. The corpus-as-programs migration moved
    # every case to this shape; these inline blocks were the last fragments
    # still reaching lli, and keeping them would have meant teaching the driver
    # to tell the two contracts apart -- scaffolding around an unfinished
    # migration rather than the end of one.
    my $ir_block = <<'END_IR';
%c1  = Constant(1) :Int
%c2  = Constant(2) :Int
%add = Add(%c1, %c2) :Int
%co  = Coerce(%add : Int -> Str) :Str
%nl  = Constant("\n") :Str
%p   = Print(%co, %nl)
return %p
control: %p
L: GREEN
END_IR

    my $return_node = Chalk::CodeGen::Harness::MdtestCorpus->build_graph_from_ir($ir_block);
    my ($L, $meta) = Chalk::CodeGen::Harness::LLVMDriver->run($return_node);

    ok(!$meta->{marked_unsupported}, 'arith-add (built from block) is not marked_unsupported');
    my $lli_out = $L->return_values->[0] // '';
    is($lli_out, '3', 'arith-add built-from-block -> lli prints 3 (matches perl)');
}

# Test 6: arith-div graph (built from block) lowers via lli and produces 0.75
{
    my $ir_block = <<'END_IR';
%c3  = Constant(3) :Int
%c4  = Constant(4) :Int
%d3  = Coerce(%c3 : Int -> Num) :Num
%d4  = Coerce(%c4 : Int -> Num) :Num
%div = Divide(%d3, %d4) :Num
%co  = Coerce(%div : Num -> Str) :Str
%nl  = Constant("\n") :Str
%p   = Print(%co, %nl)
return %p
control: %p
L: GREEN
END_IR

    my $return_node = Chalk::CodeGen::Harness::MdtestCorpus->build_graph_from_ir($ir_block);
    my ($L, $meta) = Chalk::CodeGen::Harness::LLVMDriver->run($return_node);

    ok(!$meta->{marked_unsupported}, 'arith-div (built from block) is not marked_unsupported');
    my $lli_out = $L->return_values->[0] // '';
    # Printed, not tagged: perl's Num stringification is sprintf("%.15g").
    is($lli_out, '0.75', "arith-div built-from-block -> lli prints 0.75 (got '$lli_out')");
}

# Test 7: ill-typed block (Int Add fed with Num without Coerce) fails TypedInvariant
# The builder constructs the graph; the invariant check must catch the type mismatch.
{
    my $ir_block = <<'END_IR';
%c1  = Constant(1) :Num
%c2  = Constant(2) :Int
%add = Add(%c1, %c2) :Int
return %add
L: GREEN
END_IR

    my $return_node = Chalk::CodeGen::Harness::MdtestCorpus->build_graph_from_ir($ir_block);
    ok(defined $return_node, 'ill-typed block still builds a graph');

    # But the TypedInvariant must flag violations
    my @nodes = ($return_node->inputs->[0],
                 $return_node->inputs->[0]->inputs->@*);
    my $inv = Chalk::IR::Graph::TypedInvariant->check_nodes(\@nodes);
    ok(!$inv->{ok}, 'ill-typed block fails TypedInvariant (Num input to Add without Coerce)');
    ok(scalar(@{ $inv->{violations} }) > 0, 'TypedInvariant records violations');
}

# Test 8: declared L: verdict is parsed from the block
{
    my $green_block = "Constant(1) :Int\nreturn %c1\nL: GREEN\n";
    my $gap_block   = "L: GAP(stale-read: needs program-point reads)\n";

    my $green_verdict = Chalk::CodeGen::Harness::MdtestCorpus->parse_l_verdict_from_ir($green_block);
    my $gap_verdict   = Chalk::CodeGen::Harness::MdtestCorpus->parse_l_verdict_from_ir($gap_block);

    is($green_verdict, 'GREEN', 'GREEN verdict parsed from ir block');
    is($gap_verdict,   'GAP',   'GAP verdict parsed from ir block');
}

# Test 9: N-ary (3-input) op form — TernaryExpr(%cond, %then, %else)
# This tests the generalized N-input form of the builder.
{
    my $ir_block = <<'END_IR';
%n    = Constant(5) :Int
%zero = Constant(0) :Int
%cmp  = NumGt(%n, %zero) :Boolean
%c1   = Constant(1) :Int
%c2   = Constant(2) :Int
%tern = TernaryExpr(%cmp, %c1, %c2) :Int
return %tern
L: GREEN
END_IR

    my $return_node;
    eval { $return_node = Chalk::CodeGen::Harness::MdtestCorpus->build_graph_from_ir($ir_block) };
    ok(!$@, "3-input TernaryExpr block builds without error (got: $@)");
    ok(defined $return_node, '3-input TernaryExpr block returns a defined Return node');

    if (defined $return_node) {
        my $tern = $return_node->inputs->[0];
        isa_ok($tern, 'Chalk::IR::Node::TernaryExpr',
            'Return input is a TernaryExpr node');
        is($tern->stamp_name, 'Int', 'TernaryExpr has Int representation');

        my $tern_inputs = $tern->inputs;
        is(scalar(@$tern_inputs), 3, 'TernaryExpr has exactly 3 inputs');
        isa_ok($tern_inputs->[0], 'Chalk::IR::Node::NumGt',
            'TernaryExpr cond input is NumGt');
        is($tern_inputs->[0]->stamp_name, 'Boolean', 'cond (NumGt) has Boolean repr');
        is($tern_inputs->[1]->value, '1', 'then-branch constant is 1');
        is($tern_inputs->[2]->value, '2', 'else-branch constant is 2');
    }
}

# Test 10: kwarg form — CompoundAssign(%lhs, %rhs, op: "+=")
# This tests that trailing key: value pairs become :param attrs on make().
{
    my $ir_block = <<'END_IR';
%c1   = Constant(1) :Int
%xn   = Constant("$x") :Str
%vx   = VarDecl(%xn, %c1) :Int
%c2   = Constant(2) :Int
%read = LexicalAccess(%vx, "$x_r") :Int
%sum  = Add(%read, %c2) :Int
%lhs  = LexicalAccess(%vx, "$x_l") :Int
%ca   = CompoundAssign(%lhs, %sum, op: "+=") :Int
%rx   = LexicalAccess(%vx, "$x") :Int
return %rx
control: %vx -> %ca
L: GREEN
END_IR

    my $return_node;
    eval { $return_node = Chalk::CodeGen::Harness::MdtestCorpus->build_graph_from_ir($ir_block) };
    ok(!$@, "kwarg CompoundAssign block builds without error (got: $@)");
    ok(defined $return_node, 'kwarg CompoundAssign block returns a defined Return node');

    if (defined $return_node) {
        # Walk up to find the CompoundAssign in the control chain
        my $ctrl = $return_node->control_in;
        ok(defined $ctrl, 'Return has a control_in');
        isa_ok($ctrl, 'Chalk::IR::Node::CompoundAssign',
            'Return control_in is CompoundAssign');
        is($ctrl->op, '+=', 'CompoundAssign op is +=');
        is($ctrl->stamp_name, 'Int', 'CompoundAssign has Int representation');

        my $ca_inputs = $ctrl->inputs;
        is(scalar(@$ca_inputs), 2, 'CompoundAssign has 2 inputs (lhs, rhs)');
        isa_ok($ca_inputs->[0], 'Chalk::IR::Node::LexicalAccess', 'lhs is LexicalAccess');
        isa_ok($ca_inputs->[1], 'Chalk::IR::Node::Add', 'rhs is Add');
    }
}

# Test 11: N-ary TernaryExpr block lowers via LLVMDriver and produces 1
# (cond 5>0 is true, select branch 1)
{
    my $ir_block = <<'END_IR';
%n    = Constant(5) :Int
%zero = Constant(0) :Int
%cmp  = NumGt(%n, %zero) :Boolean
%c1   = Constant(1) :Int
%c2   = Constant(2) :Int
%tern = TernaryExpr(%cmp, %c1, %c2) :Int
%co   = Coerce(%tern : Int -> Str) :Str
%nl   = Constant("\n") :Str
%p    = Print(%co, %nl)
return %p
control: %p
L: GREEN
END_IR

    my $return_node = Chalk::CodeGen::Harness::MdtestCorpus->build_graph_from_ir($ir_block);
    ok(defined $return_node, 'TernaryExpr block builds for lli test');

    if (defined $return_node) {
        my ($L, $meta) = Chalk::CodeGen::Harness::LLVMDriver->run($return_node);
        ok(!$meta->{marked_unsupported},
            'TernaryExpr (built from block) is not marked_unsupported');
        my $lli_out = $L->return_values->[0] // '';
        is($lli_out, '1',
            'TernaryExpr(5>0, 1, 2) -> lli prints 1 (cond true, select then-branch)');
    }
}

# Test 12: kwarg CompoundAssign block lowers via lli and produces 3
# ($x=1, $x+=2 -> $x==3)
{
    my $ir_block = <<'END_IR';
%c1   = Constant(1) :Int
%xn   = Constant("$x") :Str
%vx   = VarDecl(%xn, %c1) :Int
%c2   = Constant(2) :Int
%read = LexicalAccess(%vx, "$x_r") :Int
%sum  = Add(%read, %c2) :Int
%lhs  = LexicalAccess(%vx, "$x_l") :Int
%ca   = CompoundAssign(%lhs, %sum, op: "+=") :Int
%rx   = LexicalAccess(%vx, "$x") :Int
%co   = Coerce(%rx : Int -> Str) :Str
%nl   = Constant("\n") :Str
%p    = Print(%co, %nl)
return %p
control: %vx -> %ca -> %p
L: GREEN
END_IR

    my $return_node = Chalk::CodeGen::Harness::MdtestCorpus->build_graph_from_ir($ir_block);
    ok(defined $return_node, 'CompoundAssign kwarg block builds for lli test');

    if (defined $return_node) {
        # THE BLOCK IS THE OLD VarDecl DIALECT, which only the retired fallback
        # lowered: T2 refuses it by its reason, never a wrong answer.
        my ($L, $meta) = Chalk::CodeGen::Harness::LLVMDriver->run($return_node);
        ok($meta->{marked_unsupported}, 'CompoundAssign kwarg block: T2 lowers no module for it');
        like($meta->{lower_error} // '', qr/\AGAP: T2: out of its slices \(\Qa statement VarDecl\E\)/, "CompoundAssign kwarg block: refused by T2's reason");
    }
}

done_testing;
