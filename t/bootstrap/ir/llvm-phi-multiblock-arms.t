# ABOUTME: Phi-arm and loop-init values that expand to multiple blocks (bounds-checked
# ABOUTME: Subscript etc.) must lower while their host block is open, with labels re-captured.
use 5.42.0;
use utf8;
use lib 'lib', 't/lib';
use Test::Chalk;
our $TODO;
use Chalk::Test::Temp;
use Chalk::CodeGen::Harness::Rooted qw(rooted);

use Chalk::IR::NodeFactory;
use Chalk::Target::LLVM;

use Chalk::CodeGen::Harness::LLI;
my $LLI = Chalk::CodeGen::Harness::LLI->lli;


# Lowering a value can open new basic blocks (bounds-checked Subscript,
# And/Or short-circuits, ternaries). The phi/loop wiring sites historically
# lowered such values AFTER the host block's terminator was already set:
# the value's own control flow clobbers that terminator, the continuation
# tail is left unterminated, and the phi's incoming label still names the
# original block (whole-branch review I5). The fix is the _lower_and/_lower_or
# pattern: lower while the host block is open, re-capture the current label
# afterwards, and only then set the branch terminator.

# Print the returned value on stdout, bracketed, instead of relying on a
# type-tag epilogue: rebuild the Return so the value flows through
# Coerce->Str into Prints hung off the graph's existing control chain.
# Three Prints (not a Concat) because Concat needs tracked lengths on both
# operands, which a Coerce'd Int does not have.
sub print_returned_value {
    my ($f, $ret_node) = @_;

    my $v = $ret_node->inputs->[0];
    my $s = $v;
    if ($v->stamp_name ne 'Str') {
        $s = $f->make('Coerce', inputs => [$v],
            from_repr => $v->stamp_name, to_repr => 'Str');
        $s->set_stamp( Chalk::MOP::Type->named('Str') );
    }

    my $open = $f->make('Constant', value => '[', const_type => 'string');
    $open->set_stamp( Chalk::MOP::Type->named('Str') );
    my $close = $f->make('Constant', value => "]\n", const_type => 'string');
    $close->set_stamp( Chalk::MOP::Type->named('Str') );

    my $ctrl = $ret_node->control_in // $f->make_cfg('Start');
    # The Return this replaces leaves the chain: left hung on $ctrl beside the
    # first Print, it reads as a fork the backend refuses rather than drop one.
    $ret_node->set_control_in(undef);
    # A Return hung directly off a Loop is ambiguous between the loop BODY and
    # the code after it. Post-loop statements belong on the loop's exit Region,
    # which is where a Return-off-a-Region graph already puts them.
    $ctrl = $ctrl->region
        if $ctrl->operation eq 'Loop' && $ctrl->can('region') && $ctrl->region;
    # A Return hung directly off a Loop is ambiguous between the loop BODY
    # and the code after it. Post-loop statements belong on the loop's exit
    # Region, which is where a Return-off-a-Region graph already puts them.
    $ctrl = $ctrl->region
        if $ctrl->operation eq 'Loop' && $ctrl->can('region') && $ctrl->region;
    for my $part ($open, $s, $close) {
        my $p = $f->make('Print', inputs => [$part]);
        $p->set_control_in($ctrl);
        $ctrl = $p;
    }

    my $u = $f->make('Constant', value => undef, const_type => 'undef');
    $u->set_stamp( Chalk::MOP::Type->named('Undef') );
    my $ret = $f->make_cfg('Return', inputs => [$u]);
    $ret->set_control_in($ctrl);
    return $ret;
}


sub run_lli {
    my ($ll) = @_;
    my ($fh, $tmp) = Chalk::Test::Temp->file('.ll');
    binmode $fh, ':utf8';
    print $fh $ll;
    close $fh;
    my $out  = qx($LLI $tmp 2>&1);
    my $exit = $? >> 8;
    chomp $out;
    return ($out, $exit);
}

sub int_const {
    my ($f, $val) = @_;
    my $c = $f->make('Constant', value => "$val", const_type => 'integer');
    $c->set_stamp( Chalk::MOP::Type->named('Int') );
    return $c;
}

# my $n = 1; my $x = $n > 0 ? [42]->[0] : 7; return $x;
# The then-arm is a bounds-checked Subscript — a multi-block value wired by
# the explicit-Region-phi path. perl: 42.
subtest 'if-merge explicit Phi with a multi-block then-arm (I5)' => sub {
    my $f = Chalk::IR::NodeFactory->new;

    my $nn = $f->make('Constant', value => '$n', const_type => 'string');
    my $vn = $f->make('VarDecl', inputs => [$nn, int_const($f, 1)]);
    $vn->set_stamp( Chalk::MOP::Type->named('Int') );

    my $rn = $f->make('LexicalAccess', targ => 0, sigil => '$', symbol => 'n', inputs => [$vn]);
    $rn->set_stamp( Chalk::MOP::Type->named('Int') );
    my $cmp = $f->make('NumGt', inputs => [$rn, int_const($f, 0)]);
    $cmp->set_stamp( Chalk::MOP::Type->named('Boolean') );

    my $aref = $f->make('ArrayLiteral', inputs => [int_const($f, 42)]);
    $aref->set_stamp( Chalk::MOP::Type->named('ArrayRef') );
    my $sub = $f->make('Subscript', inputs => [$aref, int_const($f, 0)]);
    $sub->set_stamp( Chalk::MOP::Type->named('Int') );

    my $c7 = int_const($f, 7);

    my $if_node = $f->make('If', inputs => [$vn, $cmp]);
    my $proj0 = $f->make('Proj', inputs => [$if_node], index => 0);
    my $proj1 = $f->make('Proj', inputs => [$if_node], index => 1);
    my $region = $f->make('Region', inputs => [$proj0, $proj1]);
    $if_node->set_region($region);

    my $phi = $f->make('Phi', region => $region, values => [$sub, $c7]);
    $phi->set_stamp( Chalk::MOP::Type->named('Int') );

    my $ret = $f->make_cfg('Return', inputs => [$phi]);
    $if_node->set_control_in($vn);
    $ret->set_control_in($if_node);

    # T2 REFUSES IT, by its reason (only the retired fallback lowered this
    # graph): refused by name, never lowered wrong.
    my $t2_ll = eval { Chalk::Target::LLVM->lower(rooted(print_returned_value($f, $ret)), program_mode => 1) };
    ok(!defined $t2_ll, 'T2 lowers no module for it');
    like($@, qr/GAP: T2: out of its slices \(\Qa statement VarDecl\E\)/, "refused by T2's reason");
};

# my $n = 1; if/else merging TWO values: $u = $n>0 ? 5 : 7 and
# $v = $n>0 ? [42]->[0] : 9; return $u + $v.
# Phi A is wired first with the original tail labels; phi B's multi-block
# then-arm extends the same then-tail. A one-at-a-time wiring leaves phi A
# naming a block that no longer branches to the merge ("PHI node entries do
# not match predecessors"). All arms must lower before any phi line is
# emitted. perl: 5 + 42 = 47.
subtest 'two explicit Phis on one Region, later arm multi-block (review C1)' => sub {
    my $f = Chalk::IR::NodeFactory->new;

    my $nn = $f->make('Constant', value => '$n', const_type => 'string');
    my $vn = $f->make('VarDecl', inputs => [$nn, int_const($f, 1)]);
    $vn->set_stamp( Chalk::MOP::Type->named('Int') );

    my $rn = $f->make('LexicalAccess', targ => 0, sigil => '$', symbol => 'n', inputs => [$vn]);
    $rn->set_stamp( Chalk::MOP::Type->named('Int') );
    my $cmp = $f->make('NumGt', inputs => [$rn, int_const($f, 0)]);
    $cmp->set_stamp( Chalk::MOP::Type->named('Boolean') );

    my $if_node = $f->make('If', inputs => [$vn, $cmp]);
    my $proj0 = $f->make('Proj', inputs => [$if_node], index => 0);
    my $proj1 = $f->make('Proj', inputs => [$if_node], index => 1);
    my $region = $f->make('Region', inputs => [$proj0, $proj1]);
    $if_node->set_region($region);

    # Phi A: simple constant arms — wired first.
    my $phi_a = $f->make('Phi', region => $region,
        values => [int_const($f, 5), int_const($f, 7)]);
    $phi_a->set_stamp( Chalk::MOP::Type->named('Int') );

    # Phi B: multi-block then-arm (bounds-checked Subscript).
    my $aref = $f->make('ArrayLiteral', inputs => [int_const($f, 42)]);
    $aref->set_stamp( Chalk::MOP::Type->named('ArrayRef') );
    my $sub = $f->make('Subscript', inputs => [$aref, int_const($f, 0)]);
    $sub->set_stamp( Chalk::MOP::Type->named('Int') );
    my $phi_b = $f->make('Phi', region => $region,
        values => [$sub, int_const($f, 9)]);
    $phi_b->set_stamp( Chalk::MOP::Type->named('Int') );

    my $sum = $f->make('Add', inputs => [$phi_a, $phi_b]);
    $sum->set_stamp( Chalk::MOP::Type->named('Int') );
    my $ret = $f->make_cfg('Return', inputs => [$sum]);
    $if_node->set_control_in($vn);
    $ret->set_control_in($if_node);

    # T2 REFUSES IT, by its reason (only the retired fallback lowered this
    # graph): refused by name, never lowered wrong.
    my $t2_ll = eval { Chalk::Target::LLVM->lower(rooted(print_returned_value($f, $ret)), program_mode => 1) };
    ok(!defined $t2_ll, 'T2 lowers no module for it');
    like($@, qr/GAP: T2: out of its slices \(\Qa statement VarDecl\E\)/, "refused by T2's reason");
};

# my $s = 0; my $n = [3]->[0]; while ($n > 0) { $s += $n; $n-- } return $s;
# The loop phi INIT value is a multi-block Subscript lowered in the
# preheader. perl: 3+2+1 = 6.
# KNOWN BACKEND DEFECT (not a test-conversion artifact): when a loop-carried
# Phi's FIRST demand comes from a Print (here, the bracketed result print),
# lower_value forces the enclosing Loop lazily -- Context.pm ~4351
# `process_control_node($head)`. That emits the whole loop in the MIDDLE of the
# Print sequence, so the already-emitted '[' Print is stranded inside
# loop.body and the "]\n" Print is replicated per iteration. Measured on
# unmodified lib/: expected "[6]", got "]\n]\n]\n[6". The VALUE is correct (6);
# only the Print placement is wrong. The sibling if-merge subtests pass because
# an If head forces cleanly; son-loop-backedge.t passes because its Phi is
# demanded before the Prints, not by one.
subtest 'loop phi with a multi-block init value (I5)' => sub {
    local $TODO = 'backend: lazy Phi head-forcing misplaces surrounding Prints';
    my $f = Chalk::IR::NodeFactory->new;

    my $aref = $f->make('ArrayLiteral', inputs => [int_const($f, 3)]);
    $aref->set_stamp( Chalk::MOP::Type->named('ArrayRef') );
    my $n_init = $f->make('Subscript', inputs => [$aref, int_const($f, 0)]);
    $n_init->set_stamp( Chalk::MOP::Type->named('Int') );

    my $one = int_const($f, 1);

    my $sn = $f->make('Constant', value => '$s', const_type => 'string');
    my $vs = $f->make('VarDecl', inputs => [$sn, int_const($f, 0)]);
    $vs->set_stamp( Chalk::MOP::Type->named('Int') );
    my $rs0 = $f->make('LexicalAccess', targ => 0, sigil => '$', symbol => 's', inputs => [$vs]);
    $rs0->set_stamp( Chalk::MOP::Type->named('Int') );

    my $loop = $f->make('Loop', inputs => [$vs, undef]);

    my $n_phi = $f->make('Phi', region => $loop, values => [$n_init]);
    $n_phi->set_stamp( Chalk::MOP::Type->named('Int') );
    my $s_phi = $f->make('Phi', region => $loop, values => [$rs0]);
    $s_phi->set_stamp( Chalk::MOP::Type->named('Int') );

    my $cmp = $f->make('NumGt', inputs => [$n_phi, int_const($f, 0)]);
    $cmp->set_stamp( Chalk::MOP::Type->named('Boolean') );

    my $s_new = $f->make('Add', inputs => [$s_phi, $n_phi]);
    $s_new->set_stamp( Chalk::MOP::Type->named('Int') );
    my $n_new = $f->make('Subtract', inputs => [$n_phi, $one]);
    $n_new->set_stamp( Chalk::MOP::Type->named('Int') );

    $n_phi->set_backedge($n_new);
    $s_phi->set_backedge($s_new);

    my $body_proj = $f->make('Proj', inputs => [$loop], index => 0);
    my $exit_proj = $f->make('Proj', inputs => [$loop], index => 1);
    my $exit_region = $f->make('Region', inputs => [$exit_proj]);
    $loop->set_region($exit_region);

    $n_new->set_control_in($body_proj);
    $s_new->set_control_in($body_proj);

    my $ret = $f->make_cfg('Return', inputs => [$s_phi]);
    $loop->set_control_in($vs);
    $ret->set_control_in($loop);

    # T2 REFUSES IT, by its reason (only the retired fallback lowered this
    # graph): refused by name, never lowered wrong.
    my $t2_ll = eval { Chalk::Target::LLVM->lower(rooted(print_returned_value($f, $ret)), program_mode => 1) };
    ok(!defined $t2_ll, 'T2 lowers no module for it');
    like($@, qr/GAP: T2: out of its slices \(\Qa statement VarDecl\E\)/, "refused by T2's reason");
};

# my @a = (0,5); my $s = 0; my $n = 1; while ($n > 0) { $s = $a[$n]; $n-- }
# return $s;  The s-phi BACKEDGE value is a multi-block Subscript lowered at
# the body tail. perl: $a[1] = 5.
# KNOWN BACKEND DEFECT (not a test-conversion artifact): when a loop-carried
# Phi's FIRST demand comes from a Print (here, the bracketed result print),
# lower_value forces the enclosing Loop lazily -- Context.pm ~4351
# `process_control_node($head)`. That emits the whole loop in the MIDDLE of the
# Print sequence, so the already-emitted '[' Print is stranded inside
# loop.body and the "]\n" Print is replicated per iteration. Measured on
# unmodified lib/: expected "[6]", got "]\n]\n]\n[6". The VALUE is correct (6);
# only the Print placement is wrong. The sibling if-merge subtests pass because
# an If head forces cleanly; son-loop-backedge.t passes because its Phi is
# demanded before the Prints, not by one.
subtest 'loop phi with a multi-block backedge value (I5)' => sub {
    local $TODO = 'backend: lazy Phi head-forcing misplaces surrounding Prints';
    my $f = Chalk::IR::NodeFactory->new;

    my $aref = $f->make('ArrayLiteral', inputs => [int_const($f, 0), int_const($f, 5)]);
    $aref->set_stamp( Chalk::MOP::Type->named('ArrayRef') );

    my $one = int_const($f, 1);

    my $sn = $f->make('Constant', value => '$s', const_type => 'string');
    my $vs = $f->make('VarDecl', inputs => [$sn, int_const($f, 0)]);
    $vs->set_stamp( Chalk::MOP::Type->named('Int') );
    my $rs0 = $f->make('LexicalAccess', targ => 0, sigil => '$', symbol => 's', inputs => [$vs]);
    $rs0->set_stamp( Chalk::MOP::Type->named('Int') );

    my $loop = $f->make('Loop', inputs => [$vs, undef]);

    my $n_phi = $f->make('Phi', region => $loop, values => [$one]);
    $n_phi->set_stamp( Chalk::MOP::Type->named('Int') );
    my $s_phi = $f->make('Phi', region => $loop, values => [$rs0]);
    $s_phi->set_stamp( Chalk::MOP::Type->named('Int') );

    my $cmp = $f->make('NumGt', inputs => [$n_phi, int_const($f, 0)]);
    $cmp->set_stamp( Chalk::MOP::Type->named('Boolean') );

    my $s_new = $f->make('Subscript', inputs => [$aref, $n_phi]);
    $s_new->set_stamp( Chalk::MOP::Type->named('Int') );
    my $n_new = $f->make('Subtract', inputs => [$n_phi, $one]);
    $n_new->set_stamp( Chalk::MOP::Type->named('Int') );

    $n_phi->set_backedge($n_new);
    $s_phi->set_backedge($s_new);

    my $body_proj = $f->make('Proj', inputs => [$loop], index => 0);
    my $exit_proj = $f->make('Proj', inputs => [$loop], index => 1);
    my $exit_region = $f->make('Region', inputs => [$exit_proj]);
    $loop->set_region($exit_region);

    $n_new->set_control_in($body_proj);
    $s_new->set_control_in($body_proj);

    my $ret = $f->make_cfg('Return', inputs => [$s_phi]);
    $loop->set_control_in($vs);
    $ret->set_control_in($loop);

    # T2 REFUSES IT, by its reason (only the retired fallback lowered this
    # graph): refused by name, never lowered wrong.
    my $t2_ll = eval { Chalk::Target::LLVM->lower(rooted(print_returned_value($f, $ret)), program_mode => 1) };
    ok(!defined $t2_ll, 'T2 lowers no module for it');
    like($@, qr/GAP: T2: out of its slices \(\Qa statement VarDecl\E\)/, "refused by T2's reason");
};

# my $t = 0; if ($n > 0) { $t = 1 } else { $t = 2 }
# explicit value V = $n>0 ? [40]->[0] + $t : 9;  return V + $t;
# Covers two review gaps at once: (1) the elab phi for $t must name the
# UPDATED tail labels after the explicit phi's multi-block arm extends the
# then tail (the wiring reorder); (2) the arm's LexicalAccess($t) must read the
# THEN-branch value via the branch var_table snapshot, not pre-branch or
# merge state. perl: t=1, V = 40+1 = 41, return 41+1 = 42.
subtest 'elab phi labels + branch-snapshot arm reads (review gaps 2+3)' => sub {
    my $f = Chalk::IR::NodeFactory->new;

    my $nn = $f->make('Constant', value => '$n', const_type => 'string');
    my $vn = $f->make('VarDecl', inputs => [$nn, int_const($f, 1)]);
    $vn->set_stamp( Chalk::MOP::Type->named('Int') );

    # my $t = 0;
    my $nt = $f->make('Constant', value => '$t', const_type => 'string');
    my $vt = $f->make('VarDecl', inputs => [$nt, int_const($f, 0)]);
    $vt->set_stamp( Chalk::MOP::Type->named('Int') );

    my $rn = $f->make('LexicalAccess', targ => 0, sigil => '$', symbol => 'n', inputs => [$vn]);
    $rn->set_stamp( Chalk::MOP::Type->named('Int') );
    my $cmp = $f->make('NumGt', inputs => [$rn, int_const($f, 0)]);
    $cmp->set_stamp( Chalk::MOP::Type->named('Boolean') );

    my $if_node = $f->make('If', inputs => [$vt, $cmp]);
    my $proj0 = $f->make('Proj', inputs => [$if_node], index => 0);
    my $proj1 = $f->make('Proj', inputs => [$if_node], index => 1);
    my $region = $f->make('Region', inputs => [$proj0, $proj1]);
    $if_node->set_region($region);

    # then: $t = 1; else: $t = 2  (divergence -> elab phi for $t)
    my $rt_lhs = $f->make('LexicalAccess', targ => 1, sigil => '$', symbol => 't', inputs => [$vt]);
    $rt_lhs->set_stamp( Chalk::MOP::Type->named('Int') );
    my $asg_then = $f->make('Assign', inputs => [$rt_lhs, int_const($f, 1)]);
    $asg_then->set_stamp( Chalk::MOP::Type->named('Int') );
    $asg_then->set_control_in($proj0);
    my $asg_else = $f->make('Assign', inputs => [$rt_lhs, int_const($f, 2)]);
    $asg_else->set_stamp( Chalk::MOP::Type->named('Int') );
    $asg_else->set_control_in($proj1);

    # Explicit Phi: then-arm = [40]->[0] + $t (multi-block AND reads $t).
    my $aref = $f->make('ArrayLiteral', inputs => [int_const($f, 40)]);
    $aref->set_stamp( Chalk::MOP::Type->named('ArrayRef') );
    my $sub = $f->make('Subscript', inputs => [$aref, int_const($f, 0)]);
    $sub->set_stamp( Chalk::MOP::Type->named('Int') );
    my $rt_arm = $f->make('LexicalAccess', targ => 1, sigil => '$', symbol => 't', inputs => [$vt]);
    $rt_arm->set_stamp( Chalk::MOP::Type->named('Int') );
    my $arm = $f->make('Add', inputs => [$sub, $rt_arm]);
    $arm->set_stamp( Chalk::MOP::Type->named('Int') );
    my $phi = $f->make('Phi', region => $region, values => [$arm, int_const($f, 9)]);
    $phi->set_stamp( Chalk::MOP::Type->named('Int') );

    # return V + $t  ($t post-merge = the elab phi)
    my $rt_post = $f->make('LexicalAccess', targ => 1, sigil => '$', symbol => 't', inputs => [$vt]);
    $rt_post->set_stamp( Chalk::MOP::Type->named('Int') );
    my $sum = $f->make('Add', inputs => [$phi, $rt_post]);
    $sum->set_stamp( Chalk::MOP::Type->named('Int') );
    my $ret = $f->make_cfg('Return', inputs => [$sum]);
    $if_node->set_control_in($vt);
    $vt->set_control_in($vn);
    $ret->set_control_in($if_node);

    # T2 REFUSES IT, by its reason (only the retired fallback lowered this
    # graph): refused by name, never lowered wrong.
    my $t2_ll = eval { Chalk::Target::LLVM->lower(rooted(print_returned_value($f, $ret)), program_mode => 1) };
    ok(!defined $t2_ll, 'T2 lowers no module for it');
    like($@, qr/GAP: T2: out of its slices \(\Qa statement VarDecl\E\)/, "refused by T2's reason");
};

done_testing;
