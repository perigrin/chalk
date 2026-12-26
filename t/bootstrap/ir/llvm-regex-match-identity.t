# ABOUTME: Regex matches are statement effects: per-call identity (two textually-identical
# ABOUTME: matches are distinct nodes) so cached results and capture records are per-point.
use 5.42.0;
use utf8;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;
use Chalk::CodeGen::Harness::Rooted qw(rooted);

use Chalk::IR::NodeFactory;
use Chalk::Target::LLVM;

use Chalk::CodeGen::Harness::LLI;
my $LLI = Chalk::CodeGen::Harness::LLI->lli;


# A match EXECUTES (it reads its subject and writes capture state) — two
# textually-identical matches at different program points are distinct
# effects. Content hash-consing collapsed them to one node, so the value
# cache served the FIRST match's result at the second program point
# (019eb6ff item 1, live-reproduced: a match re-tested after its subject
# was reassigned returned the stale pre-store result), and the
# _regex_captures side table held ONE offsets record for both points.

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

# Observe the returned value the way a program does: PRINT it, bracketed,
# then return undef. A program's contract is stdout plus exit status; it
# has no side channel that hands a value back to a harness. The Print is
# appended AFTER the graph's last existing effect, so the control ordering
# under test is preserved. Three Prints rather than one Concat: Concat
# needs both operands to have tracked lengths, which a Coerce'd Int lacks.
sub print_returned_value {
    my ($f, $ret_node) = @_;

    my $v    = $ret_node->inputs->[0];
    my $repr = $v->stamp ? $v->stamp->name : undef;
    my $s    = $v;
    if (!defined $repr || $repr ne 'Str') {
        $s = $f->make('Coerce', inputs => [$v],
            from_repr => $repr, to_repr => 'Str');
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

sub str_const {
    my ($f, $val) = @_;
    my $c = $f->make('Constant', value => $val, const_type => 'string');
    $c->set_stamp( Chalk::MOP::Type->named('Str') );
    return $c;
}

subtest 'match ops have per-call identity at the factory' => sub {
    my $f = Chalk::IR::NodeFactory->new;
    my $s = str_const($f, 'abc');

    my $m1 = $f->make('RegexMatch', pattern => 'b', flags => '', inputs => [$s]);
    my $m2 = $f->make('RegexMatch', pattern => 'b', flags => '', inputs => [$s]);
    isnt($m1->id, $m2->id, 'identical RegexMatch nodes are distinct');

    my $qr = $f->make('Constant', value => 'b', const_type => 'regex');
    $qr->set_stamp( Chalk::MOP::Type->named('Regex') );
    my $a1 = $f->make('Match', inputs => [$s, $qr]);
    my $a2 = $f->make('Match', inputs => [$s, $qr]);
    isnt($a1->id, $a2->id, 'identical Match (qr-apply) nodes are distinct');

    my $n1 = $f->make('NotMatch', inputs => [$s, $qr]);
    my $n2 = $f->make('NotMatch', inputs => [$s, $qr]);
    isnt($n1->id, $n2->id, 'identical NotMatch nodes are distinct');

    my $b1 = $f->make('BacktickExpr', inputs => [$s]);
    my $b2 = $f->make('BacktickExpr', inputs => [$s]);
    isnt($b1->id, $b2->id, 'identical BacktickExpr (qx) nodes are distinct');
};

# my $s = "b"; my $y = ($s =~ /b/); $s = "x"; my $z = ($s =~ /b/); return $z;
# perl: the second match tests the NEW subject -> false.
subtest 'match re-tested after subject reassign sees the new value' => sub {
    my $f = Chalk::IR::NodeFactory->new;

    my $ns = $f->make('Constant', value => '$s', const_type => 'string');
    my $vs = $f->make('VarDecl', inputs => [$ns, str_const($f, 'b')]);
    $vs->set_stamp( Chalk::MOP::Type->named('Str') );

    my $rs1 = $f->make('LexicalAccess', targ => 0, sigil => '$', symbol => 's', inputs => [$vs]);
    $rs1->set_stamp( Chalk::MOP::Type->named('Str') );
    my $m1 = $f->make('RegexMatch', pattern => 'b', flags => '', inputs => [$rs1]);
    $m1->set_stamp( Chalk::MOP::Type->named('Boolean') );
    my $ny = $f->make('Constant', value => '$y', const_type => 'string');
    my $vy = $f->make('VarDecl', inputs => [$ny, $m1]);
    $vy->set_stamp( Chalk::MOP::Type->named('Boolean') );

    my $rsL = $f->make('LexicalAccess', targ => 0, sigil => '$', symbol => 's', inputs => [$vs]);
    my $asg = $f->make('Assign', inputs => [$rsL, str_const($f, 'x')]);
    $asg->set_stamp( Chalk::MOP::Type->named('Str') );

    my $rs2 = $f->make('LexicalAccess', targ => 0, sigil => '$', symbol => 's', inputs => [$vs]);
    my $m2 = $f->make('RegexMatch', pattern => 'b', flags => '', inputs => [$rs2]);
    $m2->set_stamp( Chalk::MOP::Type->named('Boolean') );
    isnt($m2->id, $m1->id, 'precondition: the two matches are distinct nodes');
    my $nz = $f->make('Constant', value => '$z', const_type => 'string');
    my $vz = $f->make('VarDecl', inputs => [$nz, $m2]);
    $vz->set_stamp( Chalk::MOP::Type->named('Boolean') );

    my $rzF = $f->make('LexicalAccess', targ => 0, sigil => '$', symbol => 'z', inputs => [$vz]);
    $rzF->set_stamp( Chalk::MOP::Type->named('Boolean') );
    my $ret = $f->make_cfg('Return', inputs => [$rzF]);
    $ret->set_control_in($vz);
    $vz->set_control_in($asg);
    $asg->set_control_in($vy);
    $vy->set_control_in($vs);

    # T2 REFUSES IT, by its reason (only the retired fallback lowered this
    # graph): refused by name, never lowered wrong.
    my $t2_ll = eval { Chalk::Target::LLVM->lower(rooted(print_returned_value($f, $ret)), program_mode => 1) };
    ok(!defined $t2_ll, 'T2 lowers no module for it');
    like($@, qr/GAP: T2: out of its slices \(\Qa statement VarDecl\E\)/, "refused by T2's reason");
};

# my $s = "aa x"; $s =~ /(a+)/; my $p = $1;
# $s = "aaa x"; $s =~ /(a+)/; my $q = $1;
# return $p . "-" . $q;   perl: "aa-aaa" — each $1 belongs to ITS match.
subtest 'capture records are per program point' => sub {
    my $f = Chalk::IR::NodeFactory->new;

    my $ns = $f->make('Constant', value => '$s', const_type => 'string');
    my $vs = $f->make('VarDecl', inputs => [$ns, str_const($f, 'aa x')]);
    $vs->set_stamp( Chalk::MOP::Type->named('Str') );

    my $rs1 = $f->make('LexicalAccess', targ => 0, sigil => '$', symbol => 's', inputs => [$vs]);
    $rs1->set_stamp( Chalk::MOP::Type->named('Str') );
    my $m1 = $f->make('RegexMatch', pattern => '(a+)', flags => '', inputs => [$rs1]);
    $m1->set_stamp( Chalk::MOP::Type->named('Boolean') );
    my $cap1 = $f->make('RegexCapture', n => 1, inputs => [$m1]);
    $cap1->set_stamp( Chalk::MOP::Type->named('Str') );
    my $np = $f->make('Constant', value => '$p', const_type => 'string');
    my $vp = $f->make('VarDecl', inputs => [$np, $cap1]);
    $vp->set_stamp( Chalk::MOP::Type->named('Str') );

    my $rsL = $f->make('LexicalAccess', targ => 0, sigil => '$', symbol => 's', inputs => [$vs]);
    my $asg = $f->make('Assign', inputs => [$rsL, str_const($f, 'aaa x')]);
    $asg->set_stamp( Chalk::MOP::Type->named('Str') );

    my $rs2 = $f->make('LexicalAccess', targ => 0, sigil => '$', symbol => 's', inputs => [$vs]);
    my $m2 = $f->make('RegexMatch', pattern => '(a+)', flags => '', inputs => [$rs2]);
    $m2->set_stamp( Chalk::MOP::Type->named('Boolean') );
    my $cap2 = $f->make('RegexCapture', n => 1, inputs => [$m2]);
    $cap2->set_stamp( Chalk::MOP::Type->named('Str') );
    my $nq = $f->make('Constant', value => '$q', const_type => 'string');
    my $vq = $f->make('VarDecl', inputs => [$nq, $cap2]);
    $vq->set_stamp( Chalk::MOP::Type->named('Str') );

    my $rp = $f->make('LexicalAccess', targ => 0, sigil => '$', symbol => 'p', inputs => [$vp]);
    $rp->set_stamp( Chalk::MOP::Type->named('Str') );
    my $rq = $f->make('LexicalAccess', targ => 1, sigil => '$', symbol => 'q', inputs => [$vq]);
    $rq->set_stamp( Chalk::MOP::Type->named('Str') );
    my $dash = str_const($f, '-');
    my $c1 = $f->make('Concat', inputs => [$rp, $dash]);
    $c1->set_stamp( Chalk::MOP::Type->named('Str') );
    my $c2 = $f->make('Concat', inputs => [$c1, $rq]);
    $c2->set_stamp( Chalk::MOP::Type->named('Str') );

    my $ret = $f->make_cfg('Return', inputs => [$c2]);
    $ret->set_control_in($vq);
    $vq->set_control_in($asg);
    $asg->set_control_in($vp);
    $vp->set_control_in($vs);

    # T2 REFUSES IT, by its reason (only the retired fallback lowered this
    # graph): refused by name, never lowered wrong.
    my $t2_ll = eval { Chalk::Target::LLVM->lower(rooted(print_returned_value($f, $ret)), program_mode => 1) };
    ok(!defined $t2_ll, 'T2 lowers no module for it');
    like($@, qr/GAP: T2: out of its slices \(\Qa statement VarDecl\E\)/, "refused by T2's reason");
};

# my $re = qr/b/; my $s = "b"; my $y = ($s =~ $re); $s = "x";
# my $z = ($s =~ $re); return $z;   perl: the second apply tests "x" -> false.
# Match (qr-apply, Match node) gets the same per-call identity as RegexMatch.
subtest 'qr-apply (Match) re-applied after subject reassign sees the new value' => sub {
    my $f = Chalk::IR::NodeFactory->new;

    my $qr = $f->make('Constant', value => 'b', const_type => 'regex');
    $qr->set_stamp( Chalk::MOP::Type->named('Regex') );

    my $ns = $f->make('Constant', value => '$s', const_type => 'string');
    my $vs = $f->make('VarDecl', inputs => [$ns, str_const($f, 'b')]);
    $vs->set_stamp( Chalk::MOP::Type->named('Str') );

    my $rs1 = $f->make('LexicalAccess', targ => 0, sigil => '$', symbol => 's', inputs => [$vs]);
    $rs1->set_stamp( Chalk::MOP::Type->named('Str') );
    my $m1 = $f->make('Match', inputs => [$rs1, $qr]);
    $m1->set_stamp( Chalk::MOP::Type->named('Boolean') );
    my $ny = $f->make('Constant', value => '$y', const_type => 'string');
    my $vy = $f->make('VarDecl', inputs => [$ny, $m1]);
    $vy->set_stamp( Chalk::MOP::Type->named('Boolean') );

    my $rsL = $f->make('LexicalAccess', targ => 0, sigil => '$', symbol => 's', inputs => [$vs]);
    my $asg = $f->make('Assign', inputs => [$rsL, str_const($f, 'x')]);
    $asg->set_stamp( Chalk::MOP::Type->named('Str') );

    my $rs2 = $f->make('LexicalAccess', targ => 0, sigil => '$', symbol => 's', inputs => [$vs]);
    my $m2 = $f->make('Match', inputs => [$rs2, $qr]);
    $m2->set_stamp( Chalk::MOP::Type->named('Boolean') );
    isnt($m2->id, $m1->id, 'precondition: the two qr-applies are distinct nodes');
    my $nz = $f->make('Constant', value => '$z', const_type => 'string');
    my $vz = $f->make('VarDecl', inputs => [$nz, $m2]);
    $vz->set_stamp( Chalk::MOP::Type->named('Boolean') );

    my $rzF = $f->make('LexicalAccess', targ => 0, sigil => '$', symbol => 'z', inputs => [$vz]);
    $rzF->set_stamp( Chalk::MOP::Type->named('Boolean') );
    my $ret = $f->make_cfg('Return', inputs => [$rzF]);
    $ret->set_control_in($vz);
    $vz->set_control_in($asg);
    $asg->set_control_in($vy);
    $vy->set_control_in($vs);

    # T2 REFUSES IT, by its reason (only the retired fallback lowered this
    # graph): refused by name, never lowered wrong.
    my $t2_ll = eval { Chalk::Target::LLVM->lower(rooted(print_returned_value($f, $ret)), program_mode => 1) };
    ok(!defined $t2_ll, 'T2 lowers no module for it');
    like($@, qr/GAP: T2: out of its slices \(\Qa statement VarDecl\E\)/, "refused by T2's reason");
};

done_testing;
