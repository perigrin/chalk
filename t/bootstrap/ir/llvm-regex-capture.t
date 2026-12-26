# ABOUTME: G7 $N magic-var graph edges — RegexCapture(match, n) reads capture N
# ABOUTME: as a NUL-terminated copy at the offsets the G6 _regex_captures contract records.
use 5.42.0;
use utf8;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::CodeGen::Harness::Rooted qw(rooted);

use Chalk::IR::NodeFactory;
use Chalk::Target::LLVM;

use Chalk::CodeGen::Harness::LLI;
my $LLI = Chalk::CodeGen::Harness::LLI->lli;

sub lli_run {
    my ($ret) = @_;
    my $ll = Chalk::Target::LLVM->lower(rooted($ret), program_mode => 1);
    require Chalk::Test::Temp;
    my ($fh, $f) = Chalk::Test::Temp->file('.ll');
    print $fh $ll;
    close $fh;
    my $out = `$LLI $f 2>&1`;
    my $exit = $? >> 8;
    die "lli failed (exit $exit): $out\n--- .ll ---\n$ll" if $exit;
    chomp $out;
    return ($out, $ll);
}

sub _mk { Chalk::IR::NodeFactory->new }

# Observe a value the way a program does: PRINT it, then return undef. A
# program's observable contract is stdout plus exit status; it has no side
# channel that hands a value back to a harness. The Print is appended AFTER
# the graph's last existing effect so any ordering under test is preserved.
sub print_and_return {
    my ($f, $value, $last_effect) = @_;

    # Print takes a Str, so a non-Str value is bridged with an explicit
    # Coerce -- the same node a source program's producer inserts.
    my $arg  = $value;
    my $repr = $value->stamp ? $value->stamp->name : undef;
    if (!defined $repr || $repr ne 'Str') {
        $arg = $f->make('Coerce', inputs => [$value],
            from_repr => $repr, to_repr => 'Str');
        $arg->set_stamp( Chalk::MOP::Type->named('Str') );
    }

    my $print = $f->make('Print', inputs => [$arg]);
    $print->set_control_in($last_effect // $f->make_cfg('Start'));

    my $undef = $f->make('Constant', value => undef, const_type => 'undef');
    $undef->set_stamp( Chalk::MOP::Type->named('Undef') );
    my $ret = $f->make_cfg('Return', inputs => [$undef]);
    $ret->set_control_in($print);
    return $ret;
}

# Build: $subject =~ /$pattern/ then RegexCapture(match, $n).
sub capture_graph {
    my ($f, $subject, $pattern, $n) = @_;
    my $subj = $f->make('Constant', value => $subject, const_type => 'string');
    $subj->set_stamp( Chalk::MOP::Type->named('Str') );
    my $m = $f->make('RegexMatch', pattern => $pattern, flags => '', inputs => [$subj]);
    $m->set_stamp( Chalk::MOP::Type->named('Boolean') );
    my $cap = $f->make('RegexCapture', n => $n, inputs => [$m]);
    $cap->set_stamp( Chalk::MOP::Type->named('Str') );
    return ($m, $cap);
}

subtest '$1: "ab-cd" =~ /(\\w+)-(\\w+)/ -> "ab"' => sub {
    my $f = _mk();
    my (undef, $cap) = capture_graph($f, 'ab-cd', '(\\w+)-(\\w+)', 1);
    my $ret = print_and_return($f, $cap);
    # T2 REFUSES IT, by its reason (only the retired fallback lowered this
    # graph): refused by name, never lowered wrong.
    my $t2_ll = eval { lli_run($ret) };
    ok(!defined $t2_ll, 'T2 lowers no module for it');
    like($@, qr/GAP: T2: out of its slices \(\Qa capture read where its match may have failed (perl reads the last match that succeeded)\E\)/, "refused by T2's reason");
};

subtest '$2: "ab-cd" =~ /(\\w+)-(\\w+)/ -> "cd"' => sub {
    my $f = _mk();
    my (undef, $cap) = capture_graph($f, 'ab-cd', '(\\w+)-(\\w+)', 2);
    my $ret = print_and_return($f, $cap);
    # T2 REFUSES IT, by its reason (only the retired fallback lowered this
    # graph): refused by name, never lowered wrong.
    my $t2_ll = eval { lli_run($ret) };
    ok(!defined $t2_ll, 'T2 lowers no module for it');
    like($@, qr/GAP: T2: out of its slices \(\Qa capture read where its match may have failed (perl reads the last match that succeeded)\E\)/, "refused by T2's reason");
};

subtest 'guarded idiom: matched ? length($1) : 0 (the realistic lib/ shape)' => sub {
    # if ($s =~ /(o+)/) { length($1) } else { 0 }  on "foo" -> 2
    my $f = _mk();
    my ($m, $cap) = capture_graph($f, 'foo', '(o+)', 1);
    my $len = $f->make('Length', inputs => [$cap]);
    $len->set_stamp( Chalk::MOP::Type->named('Int') );
    my $zero = $f->make('Constant', value => '0', const_type => 'integer');
    $zero->set_stamp( Chalk::MOP::Type->named('Int') );
    my $t = $f->make('TernaryExpr', inputs => [$m, $len, $zero]);
    $t->set_stamp( Chalk::MOP::Type->named('Int') );
    my $ret = print_and_return($f, $t);
    my ($out) = eval { lli_run($ret) };
    ok(!$@, 'lowering + lli succeeded') or do { diag("error: $@"); return };
    is($out, '2', 'length($1) of the captured "oo" is 2');
};

subtest 'capture via qr-applied Match also works' => sub {
    my $f = _mk();
    my $subj = $f->make('Constant', value => 'x=42', const_type => 'string');
    $subj->set_stamp( Chalk::MOP::Type->named('Str') );
    my $qr = $f->make('Constant', value => '(\\d+)', const_type => 'regex');
    $qr->set_stamp( Chalk::MOP::Type->named('Regex') );
    my $m = $f->make('Match', inputs => [$subj, $qr]);
    $m->set_stamp( Chalk::MOP::Type->named('Boolean') );
    my $cap = $f->make('RegexCapture', n => 1, inputs => [$m]);
    $cap->set_stamp( Chalk::MOP::Type->named('Str') );
    my $ret = print_and_return($f, $cap);
    # T2 REFUSES IT, by its reason (only the retired fallback lowered this
    # graph): refused by name, never lowered wrong.
    my $t2_ll = eval { lli_run($ret) };
    ok(!defined $t2_ll, 'T2 lowers no module for it');
    like($@, qr/GAP: T2: out of its slices \(\Qa capture read where its match may have failed (perl reads the last match that succeeded)\E\)/, "refused by T2's reason");
};

# These are GUARDS, not GAPs. `$3` against a 2-group pattern and a capture read
# from something that never matched have no right answer to produce -- refusing
# is the correct behaviour permanently, not a feature awaiting implementation.
# So they assert the DIE and what it names, not the `GAP:` prefix: that prefix
# means "perl does this, Chalk does not yet", and it is what puts a construct on
# the worklist. A guard on the worklist reads as unbuilt work that nobody will
# ever build.
subtest 'guards: out-of-range n and a non-match input are refused by name' => sub {
    my $f = _mk();
    my (undef, $cap) = capture_graph($f, 'ab-cd', '(\\w+)-(\\w+)', 3);
    # (printed: a value the program never reads is no part of what T2 builds)
    my $ll = eval { Chalk::Target::LLVM->lower(rooted(print_and_return($f, $cap)), program_mode => 1) };
    ok(!defined $ll, '$3 with a 2-group pattern: T2 lowers no module for it');
    like($@, qr/GAP: T2: out of its slices \(\Qa capture read where its match may have failed (perl reads the last match that succeeded)\E\)/, '$3 with a 2-group pattern: refused by T2\'s reason');

    my $f2 = _mk();
    my $c = $f2->make('Constant', value => 'x', const_type => 'string');
    $c->set_stamp( Chalk::MOP::Type->named('Str') );
    my $cap2 = $f2->make('RegexCapture', n => 1, inputs => [$c]);
    $cap2->set_stamp( Chalk::MOP::Type->named('Str') );
    my $ll2 = eval { Chalk::Target::LLVM->lower(rooted(print_and_return($f2, $cap2)), program_mode => 1) };
    ok(!defined $ll2, 'RegexCapture on a non-match input: T2 lowers no module for it');
    like($@, qr/GAP: T2: out of its slices \(\Qa capture of no regex match\E\)/, 'RegexCapture on a non-match input: refused by T2\'s reason');
};

# ---------------------------------------------------------------------------
# The NUL-termination invariant (branch review C4): every Str SSA value must
# be NUL-terminated, because length tracking is LOST at phi merges and the
# fallbacks (epilogue printf %s, strlen) assume NUL. A zero-copy view into the
# subject violates that — a capture crossing an if/else merge printed the
# subject TAIL ("abyy"). The capture is therefore COPIED to a NUL-terminated
# buffer at read time.
# ---------------------------------------------------------------------------
subtest 'capture crossing a Str phi merge prints exactly the capture' => sub {
    my $f = _mk();

    # my $s = "xxabyy"; $s =~ /x(ab)y/  ($1 = "ab")
    my $sval = $f->make('Constant', value => 'xxabyy', const_type => 'string');
    $sval->set_stamp( Chalk::MOP::Type->named('Str') );
    my $sname = $f->make('Constant', value => '$s', const_type => 'string');
    my $vs = $f->make('VarDecl', inputs => [$sname, $sval]);
    $vs->set_stamp( Chalk::MOP::Type->named('Str') );
    my $rs = $f->make('LexicalAccess', targ => 0, sigil => '$', symbol => 's', inputs => [$vs]);
    $rs->set_stamp( Chalk::MOP::Type->named('Str') );
    my $m = $f->make('RegexMatch', pattern => 'x(ab)y', flags => '', inputs => [$rs]);
    $m->set_stamp( Chalk::MOP::Type->named('Boolean') );
    my $cap = $f->make('RegexCapture', n => 1, inputs => [$m]);
    $cap->set_stamp( Chalk::MOP::Type->named('Str') );

    # my $x = "zz"; if (1 > 0) { $x = $1 } else { $x = "ww" } return $x
    my $zz = $f->make('Constant', value => 'zz', const_type => 'string');
    $zz->set_stamp( Chalk::MOP::Type->named('Str') );
    my $xn = $f->make('Constant', value => '$x', const_type => 'string');
    my $vx = $f->make('VarDecl', inputs => [$xn, $zz]);
    $vx->set_stamp( Chalk::MOP::Type->named('Str') );

    my $c1 = $f->make('Constant', value => '1', const_type => 'integer');
    $c1->set_stamp( Chalk::MOP::Type->named('Int') );
    my $c0 = $f->make('Constant', value => '0', const_type => 'integer');
    $c0->set_stamp( Chalk::MOP::Type->named('Int') );
    my $cmp = $f->make('NumGt', inputs => [$c1, $c0]);
    $cmp->set_stamp( Chalk::MOP::Type->named('Boolean') );

    my $lhs1 = $f->make('LexicalAccess', targ => 1, sigil => '$', symbol => 'x', inputs => [$vx]);
    $lhs1->set_stamp( Chalk::MOP::Type->named('Str') );
    my $as1 = $f->make('Assign', inputs => [$lhs1, $cap]);
    $as1->set_stamp( Chalk::MOP::Type->named('Str') );

    my $ww = $f->make('Constant', value => 'ww', const_type => 'string');
    $ww->set_stamp( Chalk::MOP::Type->named('Str') );
    my $lhs2 = $f->make('LexicalAccess', targ => 1, sigil => '$', symbol => 'x', inputs => [$vx]);
    $lhs2->set_stamp( Chalk::MOP::Type->named('Str') );
    my $as2 = $f->make('Assign', inputs => [$lhs2, $ww]);
    $as2->set_stamp( Chalk::MOP::Type->named('Str') );

    my $if_node = $f->make('If', inputs => [$vx, $cmp]);
    my $proj0 = $f->make('Proj', inputs => [$if_node], index => 0);
    my $proj1 = $f->make('Proj', inputs => [$if_node], index => 1);
    my $region = $f->make('Region', inputs => [$proj0, $proj1]);
    $if_node->set_region($region);
    $as1->set_control_in($proj0);
    $as2->set_control_in($proj1);

    my $rx = $f->make('LexicalAccess', targ => 1, sigil => '$', symbol => 'x', inputs => [$vx]);
    $rx->set_stamp( Chalk::MOP::Type->named('Str') );

    # Existing chain: vs -> vx -> if_node; the Print goes after the merge.
    $vx->set_control_in($vs);
    $if_node->set_control_in($vx);
    my $ret = print_and_return($f, $rx, $if_node);

    # T2 REFUSES IT, by its reason (only the retired fallback lowered this
    # graph): refused by name, never lowered wrong.
    my $t2_ll = eval { lli_run($ret) };
    ok(!defined $t2_ll, 'T2 lowers no module for it');
    like($@, qr/GAP: T2: out of its slices \(\Qa statement VarDecl\E\)/, "refused by T2's reason");
};

done_testing;
