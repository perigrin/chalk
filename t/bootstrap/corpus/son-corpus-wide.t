# ABOUTME: Phase 4 gate measurement: run EVERY mdtest corpus case through B::SoN.
# ABOUTME: Triple contract per case: behavior (lli == perl) + shape (ir-block subset) + TypedInvariant.
use 5.42.0;
use utf8;
use lib 'lib', 't/lib';
use Test::Chalk;
our $TODO;
use Chalk::Sereal::Decoder ();
use Chalk::Test::Temp;

use Chalk::IR::Loader ();
use Chalk::IR::Graph::TypedInvariant;
use Chalk::Target::LLVM;
use Chalk::CodeGen::Harness::MdtestCorpus;
use Chalk::CodeGen::Harness::Producer;
use Chalk::CodeGen::Pipeline;

my $PERL = "$ENV{HOME}/.local/share/pvm/versions/5.44.0/bin/perl";
my $SON  = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
use Chalk::CodeGen::Harness::LLI;
my $LLI  = Chalk::CodeGen::Harness::LLI->lli;

plan skip_all => "perl5-son not found at $SON" unless -f "$SON/B/SoN.pm";
plan skip_all => "perl 5.44 not found at $PERL" unless -x $PERL;

# host.md H3 ($ENV{CHALK_G7_TEST}) declares its env dependency in the case
# prose: both the perl oracle and lli inherit this runner's environment (they
# are qx() child processes). Set it so H3 gate-greens here as it does in the
# dedicated host.t runner (which sets the same var).
local $ENV{CHALK_G7_TEST} = 'hostval';

# ---------------------------------------------------------------------------
# The B::SoN pipeline (class-aware), reused shape from son-e2e.t.
# ---------------------------------------------------------------------------
sub split_class_source ($clean) {
    my @lines = split /\n/, $clean;
    my (@head, @driver, @class_names);
    my ($depth, $in_class) = (0, 0);
    for my $line (@lines) {
        if (!$in_class && $line =~ /^\s*(?:use|no)\s+/) { push @head, $line; next; }
        if (!$in_class && $line =~ /^\s*class\s+(\w[\w:]*)/) {
            push @class_names, $1; $in_class = 1; $depth = 0;
        }
        if ($in_class) {
            push @head, $line;
            $depth += ($line =~ tr/{//);
            $depth -= ($line =~ tr/}//);
            $in_class = 0 if $depth <= 0;
            next;
        }
        push @driver, $line;
    }
    # The driver body is the PROGRAM's top level, not a sub body. The old
    # `sub corpus_case { ... }` wrap supplied a VALUE CONTEXT that a real
    # program does not have — perl discards a bare trailing expression in void
    # context — so the corpus was measuring a different contract from the
    # executable one every other gate uses.
    my $prog = join("\n", @head) . "\npackage main;\n"
             . join("\n", @driver) . "\n";
    return ($prog, \@class_names);
}

# $LAST_PATH: which path the last run_through_bson's unit took (T2's $PATH via
# the pipeline): 't2', 'fallback', or undef where nothing was lowered.
our $LAST_PATH;
sub run_through_bson ($source) {
    $LAST_PATH = undef;
    (my $clean = $source) =~ s/^\s*#[^\n]*\n//gm;
    $clean =~ s/\s+$//;
    my ($prog, $class_names) = split_class_source($clean);
    my $pkg_opts = join(',', 'package=main', map { "package=$_" } @$class_names)
        . Chalk::CodeGen::Harness::Producer->wire_option;

    my ($fh, $tmp) = Chalk::Test::Temp->file('.pl');
    print $fh $prog;
    close $fh;

    my $json = qx($PERL -I$SON -MO=SoN,sereal,$pkg_opts $tmp 2>/dev/null);
    return (undef, "B::SoN produced no wire")        unless $json =~ /\S/;
    my $data = eval { Chalk::Sereal::Decoder->new->decode($json) };
    return (undef, "wire decode failed")             unless $data;
    return (undef, "no entry graph: a bare file produced no top-level graph")
        unless $data->{methods}{'main::__PROGRAM__'}
            || $data->{methods}{'main::__main__'};

    # Load and lower the entry unit through the ONE pipeline seam.
    #
    # A program states its own output: this graph prints exactly what its Print
    # nodes print. The Int:/Str: return-value epilogue that fragment harnesses
    # once read a value back through is gone, and `program_mode` — the flag that
    # suppressed it — is inert. Harnesses that need to observe a return value
    # now WRAP the graph in a Print (see Mode2Adapter::_print_returned_value).
    my $select = sub ($graphs, $mop) {
        my $g = $graphs->{'main::__PROGRAM__'} // $graphs->{'main::__main__'}
            or return ();
        my $ret = $g->returns->[0] or return ();
        return ([ 'main::__PROGRAM__', $ret ]);
    };

    my ($units, $graphs, undef, $load_err) = Chalk::CodeGen::Pipeline->new
        ->run_detail($json, $select, program_mode => 1);
    return (undef, $load_err) if $load_err;

    # (loaded again: T2 lowers the graph it is given by changing it, and what
    # is checked is B::SoN's)
    $graphs = Chalk::IR::Loader->load($json);
    my $g = $graphs->{'main::__PROGRAM__'} // $graphs->{'main::__main__'}
        or return (undef, "no loaded graph");
    return (undef, "no Return node", $g) unless @$units;
    my $unit = $units->[0];
    $LAST_PATH = $unit->{path};
    return (undef, "lower: $unit->{err}", $g) unless $unit->{ok};
    my $ll = $unit->{ll};

    my ($lfh, $lltmp) = Chalk::Test::Temp->file('.ll');
    print $lfh $ll; close $lfh;

    # STDERR captured separately, matching the perl oracle. On the success path
    # an lli diagnostic would otherwise be indistinguishable from the program's
    # own output; on a failure path it is the useful part of the report, so the
    # error branches below surface it rather than discarding it.
    my ($elfh, $eltmp) = Chalk::Test::Temp->file('.err');
    close $elfh;
    my $out = qx($LLI $lltmp 2>$eltmp);
    my $lli_err = sub {
        my $e = do { local (@ARGV, $/) = ($eltmp); <> } // '';
        $e =~ s/\s+\z//;
        return $e;
    };
    if (my $sig = $? & 127) {
        return (undef, "lli died on signal $sig: " . $lli_err->(), $g);
    }
    # A NONZERO EXIT IS A RESULT, NOT A FAILURE TO LOWER. `exit 4` and `die`
    # are how a perl program sets its status, so folding them into "did not
    # lower" makes a wrong exit status unobservable -- and makes a CORRECT one
    # unrepresentable. This read any nonzero exit as a compile failure until a
    # case (T14/T15) finally exercised it. The status is compared against
    # perl's alongside stdout, the same contract ProgramRunner uses.
    my $exit = $? >> 8;
    chomp $out;
    return ($out, undef, $g, $exit);
}

sub perl_oracle ($source) {
    (my $clean = $source) =~ s/^\s*#[^\n]*\n//gm;
    $clean =~ s/\s+$//;
    # The case IS the program: no `do { }` wrapper and no type-tag epilogue. A
    # case states its own output with say/print, exactly as the chalk side runs
    # it. The wrapper supplied a value context a program's top level lacks, so
    # the two sides were being asked different questions.
    my $prog = $clean;
    my ($fh, $tmp) = Chalk::Test::Temp->file('.pl');
    binmode $fh, ':utf8';
    print $fh $prog; close $fh;

    # STDERR is captured SEPARATELY, not folded into the comparison. Perl's
    # warnings are not program output: `say $a[9]` on an out-of-bounds read
    # prints an empty line AND warns "Use of uninitialized value in say". Chalk
    # emits no warnings, so folding stderr in made any warning-producing case
    # impossible to match, and reported it as a behaviour divergence when the
    # lowering was correct.
    #
    # A genuine oracle FAILURE must still be loud, though: dropping stderr
    # outright would let a case whose perl side dies compare empty-to-empty and
    # read as a pass. So a nonzero exit returns the diagnostic as the result,
    # which cannot match any lli output.
    my ($efh, $etmp) = Chalk::Test::Temp->file('.err');
    close $efh;
    my $out  = qx($PERL $tmp 2>$etmp);
    my $exit = $? >> 8;
    # Whether the program WROTE ANYTHING, judged before the chomp. `say(!$a)`
    # for a true $a prints a bare newline — real output that chomps to "" and
    # would otherwise be indistinguishable from a program that printed nothing
    # at all. The non-vacuity check needs the difference.
    my $wrote = length($out) ? 1 : 0;
    chomp $out;
    # A nonzero status is part of the ANSWER (`exit 4`, `die`), so it is
    # returned for comparison rather than turned into a diagnostic string. A
    # case whose oracle dies unexpectedly is still caught: its status is
    # compared against lli's, and its stdout against lli's stdout.
    return ($out, $wrote, $exit);
}

# ---------------------------------------------------------------------------
# Iterate every case in every topic file.
# ---------------------------------------------------------------------------
my @topics = sort glob('t/corpus/mdtest/*.md');

my %tally = (green => 0, gap_declared => 0, bug => 0, no_source => 0,
             shape_ok => 0, inv_ok => 0, gate_green => 0, todo => 0,
             t2 => 0, t2_gate_green => 0,
             deviations => 0);
my %by_topic;
my @bugs;
my @worklist;   # the same gaps, structured for the artifact below
my @gap_now_works;  # GAP-declared cases that have started working

for my $md (@topics) {
    my $topic = $md =~ m{/([^/]+)\.md$} ? $1 : $md;
    my $cases = Chalk::CodeGen::Harness::MdtestCorpus->parse_file($md);

    for my $case (@$cases) {
        my $title  = $case->{title} // '?';
        my $source = $case->{source};
        my $label  = "$topic: $title";

        unless (defined $source && $source =~ /\S/) {
            $tally{no_source}++;
            next;   # section with no perl block (prose)
        }

        my $verdict = Chalk::CodeGen::Harness::MdtestCorpus
            ->parse_l_verdict_from_ir($case->{ir} // '');

        # A case with NO ir block, and one whose ir block is pure-GAP, are both
        # WORK WE INTEND TO DO rather than a check that does not apply here.
        # The shape and invariant legs now say TODO for them (they used to say
        # SKIP, and the shape leg said PASS for a pure-GAP block -- absence
        # rendered as success). Counted here, at the classification point,
        # because a pure-GAP case short-circuits below before any leg runs.
        $tally{todo}++
            if !(defined $case->{ir} && $case->{ir} =~ /\S/)
            || Chalk::CodeGen::Harness::MdtestCorpus::_is_pure_gap_block($case->{ir});

        # Corpus-declared GAP: not expected to lower -- BUT RUN IT ANYWAY.
        #
        # This used to `pass()` without executing the source, which made a GAP
        # declaration unfalsifiable in both directions: a case that had SILENTLY
        # STARTED WORKING read exactly like one that still refused, and
        # GAP-message drift was invisible. Measured during the
        # bare-block-classification milestone: two cases drafted as GAP already
        # lowered correctly, and had they shipped that way they would have
        # pinned NOTHING while reading as coverage.
        #
        # So the case is executed and the declaration is CHECKED. A GAP that
        # still refuses passes quietly. A GAP that now lowers AND agrees with
        # perl is reported as a case to promote -- not a failure, because
        # working is not a regression, but it must not stay silent either.
        #
        # A GAP that lowers and DISAGREES with perl is the dangerous one: the
        # declaration was hiding a miscompile rather than an absence. That
        # fails.
        if ($verdict eq 'GAP') {
            $tally{gap_declared}++;
            $by_topic{$topic}{gap}++;

            my ($g_oracle, $g_wrote, $g_oexit) = perl_oracle($source);
            my ($g_lli, $g_err, undef, $g_lexit) = run_through_bson($source);

            my $g_agrees = defined $g_lli
                        && $g_lli eq $g_oracle
                        && ($g_lexit // 0) == ($g_oexit // 0);

            if (!defined $g_lli) {
                # Still refuses. This is the expected state for a declared GAP.
                pass("$label: corpus-declared GAP (still refuses)");
            }
            elsif ($g_agrees && !$g_wrote) {
                # AGREES, BUT ON NOTHING. Both sides printed no bytes, so the
                # comparison is empty-to-empty and verifies nothing -- the same
                # vacuity the main path guards with $vacuous. This is NOT a
                # disagreement (the first version of this arm called it one and
                # reported EIGHT false failures), and it is NOT evidence the gap
                # has closed either. Reported as what it is.
                pass("$label: corpus-declared GAP; it lowers but neither side "
                   . "prints, so nothing is verified");
            }
            elsif ($g_agrees) {
                pass("$label: corpus-declared GAP but it now LOWERS AND MATCHES perl "
                   . "-- promote it to a real case");
                push @gap_now_works, $label;
            }
            else {
                fail("$label: corpus-declared GAP that LOWERS BUT DISAGREES with perl");
                diag("  lli:  " . (defined $g_lli ? "'$g_lli'" : '(none)')
                   . "  exit " . ($g_lexit // 0));
                diag("  perl: '$g_oracle'  exit " . ($g_oexit // 0));
                diag("  A GAP declaration is a claim that this does not compile.");
                diag("  It compiled, and produced the wrong answer -- the");
                diag("  declaration was hiding a miscompile, not an absence.");
            }
            next;
        }

        my ($oracle, $oracle_wrote, $oracle_exit) = perl_oracle($source);
        my ($lli, $err, $g, $lli_exit) = run_through_bson($source);
        my $path = $LAST_PATH;
        $tally{t2}++ if ( $path // '' ) eq 't2';

        # NON-VACUITY. Now that a case runs as a PROGRAM, one that prints
        # nothing compares empty-to-empty and reads as a pass — which is
        # exactly what an UNMIGRATED case looks like, since a program's top
        # level discards a bare trailing expression in void context. Measured
        # on `my $a = 3; $a + 1`: PASS, both sides empty, nothing verified.
        #
        # Judged on whether the oracle WROTE BYTES, not on whether the chomped
        # result is non-blank: `say(!$a)` for a true $a prints a bare newline,
        # which is real output that chomps to "". Testing the chomped string
        # would mark that case vacuous and demand it be rewritten, which would
        # be this check inventing work rather than finding it.
        my $vacuous = !$oracle_wrote;
        $err //= 'vacuous: the perl oracle WROTE NOTHING, so this case '
               . 'compares empty-to-empty and verifies nothing (an unmigrated '
               . 'case: say/print the value)'
            if $vacuous;

        # The triple contract (Phase 4 gate): behavior AND shape AND invariant.
        # Behaviour is stdout AND EXIT STATUS -- a program's whole observable
        # contract. Comparing stdout alone made `exit 4` indistinguishable from
        # `exit 0`.
        my $status_ok   = ($lli_exit // 0) == ($oracle_exit // 0);

        # A DEVIATES CASE IS CHECKED AGAINST ITS DECLARED STRING, NOT perl.
        #
        # Its output is legal Perl but not byte-identical to what `perl`
        # prints, because `perl` is not self-consistent about representation:
        # the literal 9007199254740993 prints exactly while 2**53+1 prints
        # 9.00719925474099e+15, the two compare == and stringify differently.
        # Byte-identity with `perl` is not a well-defined target there.
        #
        # THE CONTRACT IS STRICTER THAN GREEN, NOT LOOSER. The case must still
        # lower, still run, still match its exit status, and its stdout must
        # equal a string a human wrote down and justified. What it loses is the
        # right to be compared against `perl`; what it gains is nothing.
        #
        # The declared string is the only mechanism that generalises: an
        # earlier draft proposed asserting `==` instead, which is meaningful
        # only for IV and NV (perigrin) and says nothing about hash order,
        # formatting or list output -- the other places a static compiler may
        # legitimately differ.
        my $expect = $oracle;
        if ($verdict eq 'DEVIATES') {
            my $dev = Chalk::CodeGen::Harness::MdtestCorpus
                ->parse_deviation_from_ir($case->{ir} // '');
            $expect = $dev->{expected};
            $tally{deviations}++;
            $by_topic{$topic}{deviates}++;
        }

        my $behavior_ok = !$vacuous && defined $lli && $lli eq $expect
                          && $status_ok;
        $err //= "exit status: perl $oracle_exit vs lli $lli_exit"
            if defined $lli && !$status_ok;

        my ($shape_ok, $shape_why) = (0, 'no loaded graph');
        my ($inv_ok,   $inv_why)   = (0, 'no loaded graph');
        if (defined $g) {
            # Each leg is exception-isolated: a die in one graph walk must
            # cost that case only, not abort the whole gap map.
            my $shape = eval {
                Chalk::CodeGen::Harness::MdtestCorpus
                    ->shape_subset_check($case->{ir}, $g->returns->[0]);
            } // { verdict => 'FAIL', missing => [], reason => "died: $@" };
            $shape_ok  = $shape->{verdict} eq 'PASS';
            $shape_why = $shape->{verdict} eq 'FAIL' && $shape->{missing}->@*
                ? 'missing [' . join(', ', $shape->{missing}->@*) . ']'
                : ($shape->{reason} // '');

            my $inv = eval { Chalk::IR::Graph::TypedInvariant->check($g) }
                // { ok => 0, violations => [{ message => "died: $@" }] };
            $inv_ok  = $inv->{ok} ? 1 : 0;
            $inv_why = $inv->{ok} ? ''
                : join('; ', map { $_->{message} } $inv->{violations}->@*);

            # The invariant above checks the PRODUCER's graph. The ir block
            # describes a DIFFERENT graph, and nothing checked that one -- so a
            # spec could assert a shape the IR forbids and stay green. Measured
            # on D1f: deleting its `predecessors:` line kept all three legs
            # green, and so did swapping it to [%proj1, %proj0], an inverted arm
            # pairing (the defect class of 44d1fa8c / 9ce43cdd).
            #
            # Folded into the invariant leg rather than added as a fourth: both
            # ask "is this a legal graph", and a case is not gate-green if
            # either the code it compiles to or the shape it documents is
            # illegal. SKIP (GAP block, unbuildable) leaves the verdict alone --
            # unbuildability is the shape leg's finding to report.
            if ($inv_ok) {
                my $spec_inv = eval {
                    Chalk::CodeGen::Harness::MdtestCorpus
                        ->spec_invariant_check($case->{ir});
                } // { verdict => 'FAIL', reason => "died: $@" };
                if ($spec_inv->{verdict} eq 'FAIL') {
                    $inv_ok  = 0;
                    $inv_why = 'ir block: ' . ($spec_inv->{reason} // '');
                }
            }
        }

        $tally{green}++,      $by_topic{$topic}{green}++      if $behavior_ok;
        $tally{shape_ok}++,   $by_topic{$topic}{shape}++      if $shape_ok;
        $tally{inv_ok}++,     $by_topic{$topic}{inv}++        if $inv_ok;

        if ($behavior_ok && $shape_ok && $inv_ok) {
            $tally{gate_green}++;
            # T2'S SHARE: gate-green AND lowered by T2, not the fallback.
            $tally{t2_gate_green}++ if ( $path // '' ) eq 't2';
            $by_topic{$topic}{gate}++;
            pass("$label: gate-green (behavior + shape + invariant)");
        }
        else {
            my @why;
            push @why, (defined $lli ? "lli '$lli' != perl '$oracle'" : $err)
                unless $behavior_ok;
            push @why, "shape: $shape_why"     unless $shape_ok;
            push @why, "invariant: $inv_why"   unless $inv_ok;
            my $why = join(' | ', @why);
            $tally{bug}++;
            $by_topic{$topic}{bug}++;
            push @bugs, "$label -> $why";

            # The same facts, kept STRUCTURED so the worklist artifact below
            # can be iterated rather than eyeballed. Which LEG failed is the
            # part that groups the work -- four cases missing the same
            # Coerce(Int -> Str) are one cause, not four -- and that grouping
            # is invisible once the legs are joined into prose.
            push @worklist, {
                topic     => $topic,
                case      => $title,
                behavior  => ($behavior_ok ? 1 : 0),
                shape     => ($shape_ok    ? 1 : 0),
                invariant => ($inv_ok      ? 1 : 0),
                why       => $why,
                (!$behavior_ok
                    ? (behavior_why => (defined $lli ? "lli '$lli' != perl '$oracle'" : $err))
                    : ()),
                (!$shape_ok ? (shape_why => $shape_why) : ()),
                (!$inv_ok   ? (invariant_why => $inv_why) : ()),
            };
            # Not a test failure: this is the gap map. Mark TODO so red = worklist.
            TODO: {
                local $TODO = "B::SoN gap (worklist, not a regression)";
                fail("$label: $why");
            }
        }
    }
}

# ---------------------------------------------------------------------------
# The map.
# ---------------------------------------------------------------------------
diag("");
diag("=== Phase 4 corpus-wide status (triple contract: behavior+shape+invariant) ===");
for my $t (sort keys %by_topic) {
    my $b = $by_topic{$t};
    diag(sprintf("  %-14s gate=%-2d behavior=%-2d shape=%-2d inv=%-2d gap=%-2d worklist=%-2d",
        $t, $b->{gate} // 0, $b->{green} // 0, $b->{shape} // 0,
        $b->{inv} // 0, $b->{gap} // 0, $b->{bug} // 0));
}
diag("");
# `deviations` IS A CEILING, NOT A FLOOR. Every other number here is a floor
# that must not fall; this one is a count that must not RISE. A deviation is
# output that is legal Perl but not what `perl` prints, and the standing
# instruction is to MINIMISE them (perigrin) -- so folding them into
# gate-green would make them invisible and let them accumulate, which is the
# exact pattern this file has recorded before (a GAP-declared case that
# silently started working; a shape leg that passed without checking
# operands). A deviation nobody counts is a deviation nobody removes.
diag(sprintf(
    "TOTAL: gate-green=%d  t2-gate-green=%d  t2=%d  behavior=%d  shape=%d  invariant=%d  gap-declared=%d  deviations=%d  todo=%d  worklist=%d  (no-source sections=%d)",
    @tally{qw(gate_green t2_gate_green t2 green shape_ok inv_ok gap_declared deviations todo bug no_source)}));
if (@bugs) {
    diag("");
    diag("=== worklist (triple-contract gaps to close) ===");
    diag("  $_") for @bugs;
}

# A declared GAP that has started working is FREE COVERAGE nobody claimed. It
# is not a failure, so it would otherwise sit unnoticed in a passing run --
# which is how a case stays declared-GAP long after the gap closed, pinning
# nothing while reading as coverage.
if (@gap_now_works) {
    diag("");
    diag("=== GAP-declared cases that NOW LOWER AND MATCH perl ===");
    diag("  (promote these: delete the L: GAP line and write a real ir block)");
    diag("  $_") for @gap_now_works;
}

# THE WORKLIST AS AN ARTIFACT, not only as scrollback.
#
# This tally was computed on every run and then discarded -- the only way to
# work through it was to run the gate (~10 minutes), read the diag block, and
# copy a case name out of the terminal. Writing it down costs one open/print
# and makes the gaps iterable: sortable by leg, groupable by cause, diffable
# between runs to see what a change actually moved.
#
# It is a REPORT, never an input. Nothing reads it back to decide what to
# test, so a stale or deleted file cannot change what the gate asserts.
{
    my $path = $ENV{CHALK_WORKLIST_OUT} // 'paad/worklist.json';
    my ($dir) = $path =~ m{^(.*)/[^/]+$};
    if (defined $dir && !-d $dir) { mkdir $dir or undef }

    # Hand-rolled JSON: this file already avoids non-core deps, and the shape
    # is three scalar types deep. Sorted for a stable diff between runs.
    my $esc = sub {
        my $v = shift // '';
        $v =~ s/\\/\\\\/g; $v =~ s/"/\\"/g;
        $v =~ s/\n/\\n/g; $v =~ s/\t/\\t/g; $v =~ s/\r//g;
        return $v;
    };

    my @rows = sort { $a->{topic} cmp $b->{topic} || $a->{case} cmp $b->{case} } @worklist;

    # WHICH PRODUCER PRODUCED THESE NUMBERS. The gate resolves perl5-son as a
    # LIVE filesystem path, so two runs of the same chalk HEAD can disagree
    # for reasons that are not in this repo at all. Measured 2026-09-02 on
    # chalk a06e4ff9: producer 88c9b7a gave gate-green=203, producer bc9b285
    # gave 201 -- the same two logical.md cases regressing because `print`
    # began stamping Scalar, so `And(Boolean, Scalar)` joins to Scalar and has
    # no machine type. Both readings were honest; without the SHA there is no
    # way to tell a chalk regression from a producer one, and I misread the
    # difference as my own until I re-measured against both.
    my $son_sha = 'unknown';
    if (my $git = qx(git -C \Q$SON\E rev-parse --short HEAD 2>/dev/null)) {
        chomp $git;
        $son_sha = $git if $git =~ /^[0-9a-f]+$/;
    }

    my @json;
    push @json, '{';
    push @json, sprintf('  "producer": "%s",', $son_sha);
    push @json, sprintf('  "gate_green": %d,', $tally{gate_green} // 0);
    push @json, sprintf('  "t2_gate_green": %d,', $tally{t2_gate_green} // 0);
    push @json, sprintf('  "t2": %d,', $tally{t2} // 0);
    push @json, sprintf('  "behavior": %d,',   $tally{green}      // 0);
    push @json, sprintf('  "shape": %d,',      $tally{shape_ok}   // 0);
    push @json, sprintf('  "invariant": %d,',  $tally{inv_ok}     // 0);
    push @json, sprintf('  "gap_declared": %d,', $tally{gap_declared} // 0);
    push @json, sprintf('  "worklist_count": %d,', scalar @rows);
    push @json, '  "worklist": [';
    for my $i (0 .. $#rows) {
        my $r = $rows[$i];
        my @f = (
            sprintf('"topic": "%s"',     $esc->($r->{topic})),
            sprintf('"case": "%s"',      $esc->($r->{case})),
            sprintf('"behavior": %s',    $r->{behavior}  ? 'true' : 'false'),
            sprintf('"shape": %s',       $r->{shape}     ? 'true' : 'false'),
            sprintf('"invariant": %s',   $r->{invariant} ? 'true' : 'false'),
            sprintf('"why": "%s"',       $esc->($r->{why})),
        );
        push @f, sprintf('"behavior_why": "%s"',  $esc->($r->{behavior_why}))
            if exists $r->{behavior_why};
        push @f, sprintf('"shape_why": "%s"',     $esc->($r->{shape_why}))
            if exists $r->{shape_why};
        push @f, sprintf('"invariant_why": "%s"', $esc->($r->{invariant_why}))
            if exists $r->{invariant_why};
        push @json, '    { ' . join(', ', @f) . ' }' . ($i == $#rows ? '' : ',');
    }
    push @json, '  ]';
    push @json, '}';

    if (open my $out, '>', $path) {
        print {$out} join("\n", @json), "\n";
        close $out;
        diag("");
        diag("worklist written to $path (" . scalar(@rows) . " open gaps)");
    }
    else {
        diag("could not write worklist to $path: $!");
    }
}

# The gate floor: the worklist is TODO (red = worklist, not regression), but
# already-certified gate-green cases must never silently regress. Raise the
# floor as the shape-contract families (019f2a50 pair) land.
cmp_ok($tally{gate_green}, q{>=}, 221, q{gate-green floor (221, raised from 220 2026-11-08: Print as a value is Maybe[Boolean]. 220 RAISED FROM 215 2026-09-03, and past the 218 it was lowered from. D2's condition is DISCHARGED: logical.md L3b/L3c/L3d were declared GAPs because their merge is Scalar -- the join of an Undef arm with a defined arm -- and Scalar had no machine encoding. It has one (%Slot); what was actually missing was four specific things, not a whole tier: no Scalar row in T1's coercion table, three backend guards written before Scalar had a type, a short-circuit merge bridging its arms against EACH OTHER rather than against the phi type, and _narrow_unknown_coercions skipping a Scalar operand because _is_narrowed (a fixpoint latch) answers false for it. D2 is vindicated rather than reversed -- Int was the wrong answer for a value undef on one path, and the honest type is what eventually lowered. THIS IS A CEILING AS WELL AS A FLOOR: a case GAPping here is a regression, not more of the same. PRIOR HISTORY OF THIS FLOOR: THE CALLEE GRAPH IS ONE OBJECT SHARED BY EVERY CALL SITE, and the value cache was keyed on node id. Measured: in `f(1)+f(2)` both Call#2 and Call#3 hold the SAME callee graph refaddr, and that graph's Multiply node has a single id and a single refaddr -- so the first inline cached the callee's body and the second site was served site 1's result with site 1's ARGUMENT baked in. The emitted LLVM contained exactly ONE `mul` for two calls: F14 printed 4 where perl prints 6, F15 printed 2 where perl prints 4, F16 printed `2 2` where perl prints `2 4`. THREE separate corpus cases because the defect is reachable three ways and a narrower fix closes only some: F14 two calls in one expression, F15 the same call NESTED in its own argument (an argument-binding fix could plausibly close F14 and not this), F16 two calls in SEPARATE STATEMENTS (a fix scoped to one expression tree does not close it). FIX (Chalk-only, _lower_call_direct): snapshot the cache before the inline and restore it after, so callee entries do not outlive the frame -- mirroring the local-scoped _arg_bind frame immediately above it. refaddr keying does NOT fix this, unlike _arg_bind's own collision: there the keys were per-node and merely needed to be unique across graphs, whereas here the callee node objects are LITERALLY IDENTICAL between sites, so the FRAME is what the scoping must follow. Snapshot-and-restore rather than a fresh empty cache, because the caller's already-lowered nodes must stay visible to the inlined body (its arg refs were lowered in the caller's context). The caller-side memo under the Call's own id is written AFTER the restore -- it must survive. `f(3)+f(3)` passed against the live defect by COINCIDENCE (one cached computation is right for both sites), which is why all three cases insist the arguments DIFFER. THE SHAPE LEG COULD NEVER HAVE CAUGHT THIS: the graph was correct all along -- two distinct Call nodes with distinct arguments -- and only the LOWERING collapsed them, so behavior was the only leg that could see it. Both F14 and F15 ir blocks were also rewritten from MEASURED output: they had expected a folded `Constant(6)`/`Constant(4)`, which nothing produces (the producer does not constant-fold across a call, and Print takes its operands directly rather than through a Concat). worklist 3 -> 0, and all four legs agree for the first time. 215; S7 pins a PVMG constant-decode defect class -- a v-string is a POK-only PVMG whose isa(B::IV) is true, so a class-ordered decode chain returned its empty integer slot and the program printed 0 where perl prints AB, with NO GAP. The decode is now FLAGS-driven, IOK/NOK before POK so a stringified number stays a number and POK-alone means Str. The case must print the CONTENT: print length(v1.2.3) folds to const[IV 3] before B::SoN sees an SV, so it passes against the live defect. 214; T16-T20 lift the nested ONE-ARMED if refusal, and the message it refused under named the wrong shape. Perl compiles a one-armed `if` and a statement MODIFIER to the SAME `and` op, so a refusal written for `print "hi" if C` inside an arm also fired on plain nested blocks -- and on every `elsif`, which is ordinary code rather than a modifier idiom and is named as a blocker by two other corpus cases. DEPTH IS NOT THE DISCRIMINATOR, measured in both directions: a four-deep nest where every level is two-armed already lowered, while a two-deep nest with a one-armed inner if did not. The discriminator is one-armed-ness PLUS a void effect. UNLIKE the three refusals lifted earlier this week, this one was SOUND -- an unbuilt path, not an expired premise -- so this is a build, not a lift. What it builds is not new: the main walk's &&/|| handler already constructs exactly this (If + Proj(body)/Proj(continue) before the arm walk, effect emitted on its own Proj, merge() Regioning after) for the same op in the same context, 3900 lines above the refusal. The nested handler now does the same. A SECOND defect surfaced only once that was built: the arm SCANS bail at a nested branch (correct -- descending would attribute an effect to the wrong arm for value purposes), so the OUTER branch saw no effect and took the value-merge path while the inner built control flow beneath it. The inner guard was swallowed -- ONE If for two source-level ifs -- and its effect fired unguarded: `if(C){if(C){print}}` printed NOTHING, and a nested die exited 0 where perl exited 255. The scans now DESCEND for the needs-control-flow question only, which is arm-independent, sharing ONE seen-set across the recursion -- a per-call set recursed forever on real branchy code (Deep recursion, then a Killed process, caught by t/b-son-backend.t). TWO SHAPES STAY REFUSED, and both were found by tests asserting a GAP that had stopped firing -- each verified BEHAVIOURALLY before being believed rather than updated: an ELEMENT STORE (routing it through dropped the store silently -- `if($c){if($d){$a[0]=9}} $a[0]` printed 1 where perl printed 9, and BOTH guard polarities printed the same thing, needs the memory-Phi merge this handler does not build) and a void CALL (a Call is both a value and an effect and was emitted on BOTH paths -- "helped" printed twice where perl printed it once; that is the Call classification problem, not this handler's). A GAP is recoverable; a wrong answer is not. Five cases: T16 the target shape, T17 its bilateral partner (inner guard false -- a build that paired the merge arms backwards passes T16 and fails here), T18 elsif, T19 the die leg, and T20 the NEGATIVE guard -- a rebind-only nested body must keep the cheaper value merge and build NO If at all, without which a change routing every arm through control flow would pass all four positives and regress the common case. T16-T19 go RED with the producer fix reverted; T20 correctly stays green. Verified across 20 bilateral shapes matching perl on stdout AND exit status. 209; R25-R27 fix a LIVE invalid-IR bug, found by probing the gap the previous lift left open -- every measurement in this arc had been ONE BRANCH DEEP. Nest the mixed-effect shape (an outer if whose arm holds an inner if whose arms store an element AND rebind) and lli rejected the module outright: "Instruction does not dominate all uses!" -- a phi naming a value defined IN the merge block as arriving from the else block. PRE-EXISTING, not a regression: verified by restoring the just-lifted refusal and reproducing it unchanged, so that refusal never covered this shape. CAUSE: the producer's arm walk STOPPED at a Region, because descending into another merge's arms would attribute the slot to the wrong branch -- right for a flat branch, but for a nested one the outer arm IS the inner Region, so the walk returned nothing and the all-or-nothing guard dropped predecessors for the OUTER Phis entirely; the backend then searched and paired backwards. FIX (perl5-son): step THROUGH a nested Region to Region.head's control_in, which is the outer Proj. The outer Phis now carry [%oproj1, %oproj0] while the inner carry [%iproj0, %iproj1] -- DIFFERENT arm orders at the two merges, which is precisely why each must be RECORDED rather than derived. Three polarities pinned (inner true, inner false, outer false) because the two merges pair independently and a fix getting only one right would pass a single case. 206; R21-R24 lift the SECOND 2b-3 refusal -- the backend one. An arm that BOTH stores an element and rebinds a scalar merges a memory-Phi and a value-Phi on the same Region, and the backend refused outright because "the value-Phi's arm order for this shape is not yet reconciled with the element store". That is a PAIRING claim, and pairing stopped being a search: the value-Phi carries predecessors naming the Proj each value arrives from, so the arm is a field read. Both Phis hang off the same Region with the SAME predecessors; telling memory from value is what makes it lowerable. Re-measured across 14 bilateral shapes before lifting -- store-then-rebind and rebind-then-store, a print ahead of both, a Str rebind, two stores in one arm, an if/ELSE where both arms store and rebind, and a HASH element store -- all 14 matching perl on stdout AND exit status. Pinned on BOTH aggregate kinds (array R21/R22, hash R23/R24) because array and hash take different payload paths and a memory-Phi correct for one only would otherwise pass. 202; D1h-D1k LIFT the 2b-3 refusal and pin what it was hiding. A one-armed if whose arm both prints and rebinds -- a void effect plus a value merge in one arm -- was refused outright by the producer because the backend could not PLACE the value-Phi: the arm's control chain ends on the PRINT, not on the Proj. f2971b5f placed the Phi and 9ce43cdd taught the lookup to walk the chain back to the Proj, which is precisely this shape, and the refusal outlived its defect by two days. Re-measured across 14 bilateral shapes before lifting -- block form, statement-modifier spelling, two rebinds, both-arms, read-after-call, Str rebind -- all 14 matching perl on stdout AND exit status. Two bilateral pairs land here (Int at D1h/D1i, Str at D1j/D1k) because the defect class is an INVERTED pairing, which reads plausible on one polarity; both earlier Phi-pairing miscompiles hid exactly that way. Note the Region inputs are asymmetric -- %proj1 (bare false arm) and %pr (the true arm's Print) -- one Proj and one effect in the same Region, which is why arm identity must be RECORDED rather than pattern-matched. NOT LIFTED, and deliberately: an arm that rebinds a scalar AND stores an element still refuses in the backend. CORRECTION to what this message said at 198 -- I wrote that the producer silently DROPS the element store there. It does not. Measured from the JSON wire at COMPILE phase, main::f carries ArrayRef, MemStart, Subscript, Assign pinned to the true Proj by control_in, and BOTH merge Phis. The drop I saw was a probe artifact: the SAME translate() call on the SAME sub gives Assign=1 at compile phase and Assign=0 at RUNTIME, because perl has released the array ops by then. So the surviving refusal is a lowering gap over a WELL-FORMED graph, which is the honest arrangement rather than the alarming one. Retracted in perl5-son dc14569. 198; D1f/D1g give the corpus its FIRST branch-merge Phi. Every other Phi across 198 cases is a loop Phi (structurally exempt -- its values pair with entry/back edges) or sits in a GAP-declared case the harness passes WITHOUT running, so the merge-Phi shape -- the one all three pairing miscompiles came from (44d1fa8c, 9ce43cdd) -- was unspecified. Both polarities lower GREEN and match perl bilaterally. Two things measured while adding them, neither predicted: (1) the producer collapses a PURE-armed if/else to a TernaryExpr with NO Phi at all, so only EFFECTFUL arms build the shape -- which is why no existing case had it; (2) the corpus kwarg grammar is one value per key, so a bare `predecessors: %a, %b` silently bound %a and swallowed %b as a third positional INPUT, producing a 3-value Phi over a 2-input Region. That now croaks and the bracket form is required. HONEST LIMIT, verified by mutation: the `predecessors:` line is not checked by ANY leg -- deleting it AND swapping it to [%proj1, %proj0] both leave all three legs green, because the invariant leg runs TypedInvariant on the PRODUCER graph and the shape leg is a subset match that ignores the field. The line documents real producer output; it is not an independently enforced contract. 196; A COERCION IS A CONVERSION, NOT A SUBSUMPTION -- and the coercion TARGETS were already written down. TypeLibrary records builtin and operator signatures PER ARGUMENT POSITION (length => arg_types ['Str'], substr => ['Str','Num','Num'], eq => Str,Str->Boolean), which is exactly "what does this position want its operand coerced to". Nothing asked it. Coercion insertion keyed off %_STR_CONTEXT_OPS, a THREE-NAME hand-written list (Print StrEq StrNe) that was position-blind and had no Length entry, so length($n) on an Int reached the backend uncoerced and GAPped at Context.pm:3968 -- while the answer sat unread one file over, and perl says length(12345) is 5. That list is DELETED and replaced by TypeLibrary::operand_repr_for_ir_op, asked PER POSITION. It picks up the five string comparisons the old list omitted (StrLt StrGt StrLe StrGe StrCmp) with NO code change, because the signature already said so. Three findings, each measured rather than reasoned, and the second two were regressions I caused and had to measure my way out of. (1) A COERCION IS NOT A SUBTYPE RELATION. Gating insertion on is_subtype(repr,want) un-lowered SIX cases whose Boolean/Slot operands print perfectly well: Boolean is a SIBLING of Str under Scalar, no subtype relation holds in either direction, yet Boolean->Str is a perfectly defined conversion. Whether a coercion EXISTS is a question about the PAIR -- answered by %_COERCIBLE_TO, mirroring the arms _lower_coerce actually implements -- and subtyping is required only to reject a NARROWING. (2) Exempting Str wholesale instead then un-lowered EIGHT more, by stringifying the ArrayRef operand of `scalar @a`. (3) THE ROOT OF THAT: perl's `length` is STRICTLY Str. Measured, length(@a) on a 3-element array is 1, NOT 3 -- @a goes to scalar context yielding 3, then length("3") is 1 -- and `scalar(@a)` is not an operator at all, its optree is a bare padav in scalar context with no op of its own. Chalk's producer nonetheless mints a Length node for BOTH (FromOptree.pm:1362, "scalar context and yields the element count (a Length)"), so ONE IR node stands for two unrelated source constructs and only LOOKS polymorphic. TypeLibrary is RIGHT that length is Str-only; the NODE is overloaded. %IR_OP_ACCEPTED_REPRS bridges it EXPLICITLY, labelled as a producer conflation rather than a fact about perl, until the node is split -- the same split `$#a` already got for being Length-1 rather than Length. Print stays OUT of the signature path deliberately: the builtin is variadic over Any because perl flattens a LIST into it, the NODE's Str-only contract is a different claim, and conflating them rejects `print @a`. That contract is stated on the node in %_NODE_OPERAND_REPR. New case strings.md S13. gate-green 195->196. Prior: "PRINT TAKES STR" IS TWO CLAIMS ABOUT TWO LAYERS, and the corpus pinned neither for an ARRAY argument. `Print(Str...)` is the IR NODE's signature, enforced by %_STR_CONTEXT_OPS in IR/Loader.pm and keyed by IR OP NAME. `print => arg_types => ['Any']` is the SOURCE BUILTIN's parse-time signature, in Grammar/Perl/TypeLibrary.pm and keyed by PERL BUILTIN NAME. They are not in conflict and they are not redundant: measured, TypeLibrary never names an IR node at all (grep for 'Print' across lib/Chalk/Grammar/ and lib/Chalk/Bootstrap/Semiring/ returns nothing), so the two tables share no vocabulary. A plan to "fix TypeLibrary to agree with the landed Print contract" by tightening arg_types to Str would have REJECTED THIS PROGRAM AT PARSE TIME -- TypeInference.pm:391 returns undef on a signature mismatch, killing the parse rather than requesting a coercion, and Array sits on the collection branch (Array -> List -> Any), disjoint from Str. Measured against type_satisfies: Array, Hash, List, Undef, Boolean, ArrayRef, Object, Code and Regex ALL pass against Any and ALL fail against Str, so `print @a`, `print undef` and `print $ref` would each stop compiling. The `Any` is deliberate and self-documented three lines above the print entry, where die/warn carry the identical comment: "variadic: accept scalars and arrays via flattening". NONE OF THAT WAS PINNED. Every pre-existing print/say case passes a SCALAR, so the whole family would have stayed green while `print @a` broke -- the same vacuous-coverage shape that has now bitten this corpus repeatedly, and the reason this case exists rather than a note in a plan. What the case fixes in place: the array is flattened at the PRODUCER's build site into its three elements, each Int element gets its OWN Coerce(Int->Str), and the Print receives three Str operands -- it never sees an aggregate, which is exactly why the IR-node contract can stay single-representation while the builtin stays variadic. The ArrayRef node is built but is dead: not on the control chain and not an input to the Print, so a real element read would consume it and here nothing does. Verified end-to-end through ProgramRunner before the case was written: lli stdout "123" exit 0, perl stdout "123" exit 0. gate-green 194->195; gap-declared unchanged at 22. Prior: A TERMINATING ARM IS CONTROL FLOW, and BEHAVIOUR NOW INCLUDES EXIT STATUS. An arm that terminates -- `exit`, `die` -- needs real control flow for the same reason a void-call arm does, but the void-branch gate keyed only on an element store or a void call. An arm whose ONLY content is a terminator is neither, so NO If was built at all: the terminator was left off the control chain and the statement after the branch ran unconditionally. Measured on `my $c=1; say 1; exit 4 if $c; say 2;` -- perl gives "1\n" and exit 4, chalk gave "1\n2\n" and exit 0. Wrong stdout AND wrong status, with no diagnostic. `die` in the same shape had the identical defect and predates `exit` lowering entirely; an if/ELSE with a die arm already worked (T2), which is exactly what made it look covered. The fix is one term in the gate plus teaching _arm_has_die that `exit` is the same CLASS as `die` -- a path that leaves and does not rejoin, differing only in the status it sets. Three new cases, T14/T14b/T15, bilateral on the guard: the pre-fix compiler PASSED the untaken polarity (it dropped the guard and always fell through), so a test of that side alone reads green over the miscompile. The gate also now compares EXIT STATUS alongside stdout. son-corpus-wide.t read any nonzero lli exit as failure-to-lower, which made a wrong status unobservable and a CORRECT one unrepresentable -- `exit 4` was indistinguishable from `exit 0`. That defect was recorded but left unfixed for want of a case that exercised it; T14/T15 are that case. Prior: A MERGE COERCES ITS ARMS. Perl's merges yield one of their OPERANDS -- measured, `my $a=5; my $b="hi"; $a && $b` is "hi" and with $a=0 it is 0 -- so the arms genuinely differ in machine type, while the backend's merge is ONE select/phi needing ONE type. The arms are bridged to the merge's own repr, which the loader already computed as their JOIN: the operator rule (Part J) applied to a merge. NOT a wider repr on the node, and NOT a tagged cell -- the node was never the problem, the ARMS are, and widening the node would leave the select ill-typed anyway. Three sites shared the defect and now share the rule: TernaryExpr, &&/|| (both), and the single-exit Region Phi. The bridge must be emitted where each value is LIVE -- in the arm's own block, not next to the phi -- or it references a value from a block it never flowed to, which is invalid IR rather than a wrong answer. And/Or also moved from the loader's 'same' repr rule to 'join': measured, join is a strict superset here (it still types Boolean&&Boolean -> Boolean and Int&&Int -> Int, and additionally types Int&&Str -> Str and Int&&Num -> Num), because 'same' existed only to reject what could not be lowered. Boolean mixed with a chain member still joins to undef and stays a loud GAP. A Str merge needs TWO phis -- a Str is a (ptr,len) pair -- and the length phi is not optional: without it the result pointer has no tracked length and the first consumer GAPs. This closes logical L3c, which the corpus-as-programs migration had cost: GAP-declared one commit ago, GREEN now. Prior: THE CORPUS IS NOW PROGRAMS. Every case is compiled AS ITSELF -- no `sub corpus_case { ... }` wrap, no `do { }` on the oracle side, no Int:/Str: type-tag epilogue -- which is the same contract ProgramRunner and the executable gate already used. The wrap was not a harmless convenience: it supplied a VALUE CONTEXT that a program's top level does not have (perl discards a bare trailing expression in void context), so the corpus was measuring a contract no executable has, and a case could pass here while the same file compiled as itself produced nothing. A NON-VACUITY check lands with it, and it is mandatory rather than tidy: without it an unmigrated case compares empty-to-empty and reads as a PASS -- measured on `my $a = 3; $a + 1`, which passed while verifying nothing. It is judged on whether the oracle WROTE BYTES, not on whether the chomped text is non-blank, because `say(!$a)` for a true $a prints a bare newline that chomps to "" and is real output. THE COUNT WENT DOWN BY ONE, deliberately: logical L3c was GREEN as a fragment and is GAP-declared as a program. Wrapping its trailing value in say() makes the fall-through arm carry say's Boolean while the early `return 99` still carries Int, so its merge Phi has arms of different types -- which perl agrees about (f(3) returns 1, f(undef) returns 99) and which a single-repr Phi cannot express. That is a real capability gap, tracked, and NOT this migration's to close: the same root GAPs `&&`/`||` with no wrapper anywhere near it. The transform also had a third defect, fixed here: it treated ANY trailing close-brace as a block close, so a hash subscript was declined as a non-value shape and six hash cases (R3, R5, R7, R10, R19, R20) silently stayed fragments. A close-brace ends a statement only when its matching open-brace started a BLOCK -- a brace following a SIGILLED identifier, an arrow, or another closing bracket is a subscript. Prior: the void-arm scans bound their walk by op ADDRESS but every caller passed a B::OP OBJECT. A ref numifies to its SV address, which never equals an op address, so the bound NEVER FIRED and each scan ran from the arm to the end of the sub -- then reported effects belonging to LATER statements as if they were in the arm. `$x = 1 if $n > 0; print $x;` is a pure scalar rebind whose print is the NEXT statement; the overrun found that print, called it an in-arm void call, routed a plain value select down the memory-SSA branch path, and hit the 2b-3 "void call combined with a scalar rebind" GAP. Four predicates shared the defect -- _arm_has_element_store, _arm_has_void_call, _arm_has_die, _arm_has_field_store -- and ALL of their call sites passed the object form, so this was one bug written in eleven places rather than eleven bugs. The bound is now normalised INSIDE each predicate (_op_addr accepts either form), which is why the fix is not eleven call-site edits: a caller cannot pass the wrong thing. Two new GREEN cases, control-flow D11/D11b, bilateral on the guard -- without the FALSE partner D11 passes against a modifier taken unconditionally. gate-green 189->191, and the corpus-as-programs migration goes from 2 short to 1. Prior: an aggregate ELEMENT can hold more than an Int. A `%Slot` is {i1 defined, i64 payload} and a `%HashEntry` inlines the same pair, so an element is ONE MACHINE WORD -- but Str is a (ptr,len) pair, too wide, and Num is one word that is not an integer. Every construction site had open-coded its own repr dispatch, each admitting a different subset, and the widest admitted Int plus raw pointers. One rule now covers all of them, _box_payload: Str allocates a heap %StrPair and stores its ADDRESS, Num bitcasts, Boolean zero-extends, refs ptrtoint, Int passes through. The READ side is the exact inverse and MUST land with it -- boxing without unboxing turns a loud GAP into a silent miscompile, printing a heap address where a string belongs (measured: `$a[1]` of ("hi","there") printed 94799381086576). The Str read also re-registers the string LENGTH, or length() on an element reads whatever the length table last held. Element STORES are deliberately still a GAP for Str and Num: a container's element repr is inferred from its LITERAL INITIALIZERS alone (_element_repr), so a store that CHANGES the element type is invisible to inference and every read stays stamped at the old repr -- the store boxes correctly and the read unboxes as the wrong type. Five new GREEN cases, references R16-R20, covering both containers across both non-Int scalar reprs plus length(). gate-green 184->189. Prior: an UNINITIALISED lexical is Undef, and the join is derived from the TYPE LATTICE rather than a hand-kept rank table. `my $a; $a // 9` reached the backend with an untyped DefinedOr, which read as a defective merge and was not: a merge carries the JOIN of its arms, so the join of an unknown with an Int is unknown -- the merge computed the right answer from a wrong input, and inference had simply never typed the declaration. TWO defects were stacked, and fixing only the first left the symptom in place: (1) a bare `my $a;` (an LVINTRO padsv in void context with no store) now binds an Undef constant, because perl is unambiguous that such a variable IS undef and Undef is a first-class representation -- not "unknown", which would discard a fact we have; (2) the join still could not combine Undef with Int, because Undef is NOT on the Int <: Num <: Str chain and was skipped as unrankable. Undef contributes no value to widen, so it is dropped before the join and the defined arm's type wins. The join itself no longer uses %_REPR_RANK = (Int=>0, Num=>1, Str=>2): that table was the lattice's own chain re-encoded as integers, a second copy of what TypeLibrary already states, and it existed in TWO places in this file. Both now call _join_repr, which asks TypeLibrary::is_subtype for the candidate that is a supertype of every arm. The lattice also EXPLAINS the exclusions the rank table could only record as absence -- Undef and Boolean are siblings under Scalar, verified: Int <: Num <: Str all hold, Undef <: Str, Undef <: Num, Boolean <: Str and Boolean <: Num all do not. Two new GREEN cases, logical.md L3d/L3e, bilateral on whether the LHS is defined -- without the partner, L3d passes against a `//` that always takes the right arm. gate-green 182->184. Prior: the LOADER inserts the Str-context coercions the PRODUCER cannot. Print(Str...) and StrEq/StrNe(Str,Str) take Str and a non-Str operand is bridged by a Coerce(X->Str), which the producer inserts at its build site -- but only for an operand carrying a STAMP there. A method or direct call has NO return type until the loader resolves the callee, so for `print $obj->method` the producer sees an unstamped operand and correctly declines to guess; the operand then arrived at the backend typed Int with no coercion in front of it and GAPped as "Print of a Int arg" even though the producer had done nothing wrong. _insert_str_coercions runs LAST in from_json, after every repr fixpoint, because that is the first point the operand's representation is known. It is idempotent (an operand already produced by a Coerce is skipped) and it declines an operand whose repr is still undef -- coercing that would be the same guess the producer refused, and the backend's GAP names the node that actually needs a type. Found by re-running the corpus-as-programs migration: 21 of its failures were this one shape, all in classes.md, where every case prints a method result. New GREEN case classes.md "print a method-call result". gate-green 181->182. Prior: `eq` TAKES STR, so a Num operand is coerced rather than `eq` learning a representation. StrEq/StrNe's signature is (Str, Str) and a non-Str operand now arrives through an explicit Stringify inserted at the producer build site -- the same treatment Print's arguments get. _str_compare_operand used to call _emit_int_to_str ITSELF, so the int-to-decimal renderer lived in TWO places (inside the comparison and inside Stringify) and Num was declared "unbuilt for eq/ne" even after Stringify could already render one. Routing the operand through the coercion made Num work with no new rendering code: that is the third operator (after Print and Add) where a per-type case turned out to be a coercion in disguise. This closes t/base/num.t's CENTRAL idiom, `$a = 0.1; $a eq "0.1"`. Also fixes a pre-existing miscompile found by it: a Num constant whose value is INTEGRAL arrives as a bare integer literal (`1e3` and `2.0` both reach the backend as "1000"/"2") and LLVM rejects an integer constant in a double operand -- `say 1e3` emitted `fadd double 0.0, 1000` and lli refused the module entirely, exit 1 with NO output. Emitted as a double now. Three new GREEN cases in logical.md: L6f (`$a eq "0.1"` -> y), L6g its bilateral partner (`$a eq "0.2"` -> n, without which L6f passes against a comparison that always answers true), and L6h the integral-float case pinning both halves -- the constant emitted as a double AND %.15g rendering it as perl does, "1000" not "1000.0" or "1e+03". gate-green 178->181. Prior: A Num STRINGIFIES, so a float can be printed. Perl's float stringification IS `%.15g` -- shortest 15 significant digits, trailing zeros stripped, exponent form outside a range. Measured against perl 5.42 on every corpus float AND on t/base/num.t's hard cases (0.1, 1e+34, 1.000001, 10.01, 123.456, 0.0005), sprintf("%.15g") reproduces perl EXACTLY in all of them, so this is not an approximation of a bespoke dtoa -- it is perl's rule. That retires the "float formatting is a subsystem" estimate recorded in Part G1 and Part I5: the work was one arm in _lower_stringify, not a dtoa implementation. snprintf renders it, called twice -- once with a null buffer to learn the length, then into a buffer of exactly that size, because the length is what the (ptr,len) Str pair needs and computing it another way would re-implement %g. Same host-interface class as the printf Print already emits: a plain C function, not libperl. Three new GREEN cases: say 0.75; say 0.1 (the case that separates real float formatting from a decimal shortcut -- the stored double is 0.1000000000000000055511151231257827 and perl prints 0.1, so a renderer emitting the stored value or a fixed decimal count fails here while passing every other case); and a COMPUTED `$a / $b` over two Int package scalars, which exercises Slice A's Coerce(Int->Num) chain into the renderer rather than a folded literal. The previously GAP-declared Stringify-from-Num case flipped GREEN. gate-green 175->178; gap-declared 23->22. Prior: PRINT TAKES STR. Print(Str...) is one operator over one representation; a non-Str argument is coerced by an explicit Stringify inserted at the producer build site, exactly as Divide's Int operands are coerced to Num. Print previously lowered Str AND Int itself while Stringify separately knew how to render an Int, so the same conversion lived in two places and teaching Print a new type meant teaching both -- Boolean, Num and Slot were GAPped in Print even though the coercion node was their natural home. Now only the coercion learns a type. That immediately bought Bool: it stringifies to perl's own spelling, "1" when true and the EMPTY STRING when false, with the LENGTH selected alongside the pointer because a Str value is a (ptr,len) pair -- selecting only the pointer would print one byte of the empty string, which is what the bilateral false case catches. Three new GREEN cases in statements.md plus one GAP-declared: the coerced mixed list, the bilateral Boolean pair (say(1==1) -> "1", say(1==2) -> empty), and Stringify-from-Num declared GAP -- float-to-string formatting is unbuilt, the same dtoa subsystem t/base/num.t is blocked on, and with Print reduced to one representation it is now the ONLY place that has to learn it. gate-green 172->175; gap-declared 22->23. Prior: `say` lowers. It is `print` with a trailing newline, DESUGARED at the producer build site into the same Print node with a "\n" operand appended, rather than given a node of its own -- so the control pin, the arm-effect predicates and the backend's _lower_print all see ONE operator and need no `say` case. Its OpMap entry maps it to a generic Call, which the print branch pre-empts; before this it reached the backend as an unlowered Call ("cannot lower op=Call"). The arm-effect predicate had to learn it too: a `say` in a branch arm is a statement effect exactly as a `print` is, and an unrecognised one lands on the shared control so BOTH arms fire -- the same silent miscompile the print case exists to prevent. Four new GREEN cases in statements.md, all EXECUTING: a plain `say "hi"`; `say "a","b","c"` proving exactly ONE newline is appended to the LIST rather than one per operand; and a bilateral if/else pair whose two polarities differ only in the guard's value, which is what discriminates a guarded effect from one that fires unconditionally. Plus one GAP-declared: `say STDOUT ...` sets OPf_STACKED and gets the same loud refusal `print STDOUT ...` does. WHY THIS MATTERS BEYOND `say`: a corpus case is currently wrapped by the harness in `sub corpus_case { ... }`, and that wrapper is not just a name -- it supplies a VALUE CONTEXT. A program's top level is void context, so perl discards a bare trailing expression there before the producer sees it (`1 + 2` as a program compiles to `enter; nextstate; leave` -- nothing). Making a case a real program therefore needs its value made observable, and `say` is the operator that does it. gate-green 168->172; gap-declared 21->22. Prior: a Num PACKAGE SCALAR lowers (`our $a = 0.5`). A package scalar had exactly two slot kinds -- one i64 for Int, a two-slot (ptr,len) pair for Str -- so a Num RHS GAPped at "only Int and Str package scalars are lowered". Num gets a THIRD kind: one module-level `double` slot @pkg_<stash>_<var>_num, zero-init, registered through _pkg_num_globals so store and read resolve the same slot and the preamble emits it once. Its own global rather than reusing the Int i64: a double through an i64 slot would truncate or force a bitcast at every access, and the read side could not tell which face the bits hold. TypedInvariant also had to move: it required Add/Subtract/Multiply operands to be exactly Int, which contradicted the backend's own documented contract (Context.pm:703 -- the repr-join widens an Add over any Num operand to Num and _lower_binop_int emits fadd, _lower_as_double sitofps an Int operand). That requirement had simply never been reachable, because no Num could get into an Add before this. It now reads Num and is satisfied through SUBTYPING (Int <: Num, TypeLibrary::is_subtype) rather than by enumerating [Int Num] beside a lattice that already says so. The subtype rule is NOT global and is judged against the NODE's own repr, not the table entry: Add:Num over (Int,Num) conforms and sitofp bridges it, while Add:Int over (Int,Num) is still a VIOLATION -- an Add carrying a Num operand cannot be stamped Int without dropping the fraction, and an exact-match-first rule would have re-admitted it since the operand matches the table's 'Num' literally. Concat stays exact (Int <: Num <: Str would otherwise stop requiring the explicit Stringify node an i8*/len pair needs) and Divide stays exact (Slice A's Coerce(Int->Num) is what makes 3/2 be 1.5). Four new GREEN cases, all EXECUTING, none printing the float -- rendering a Num to perl's exact precision is dtoa, a separate subsystem, so the value is observed through arithmetic and comparison: variables.md A21 (`our $a = 0.5; ($a+0.5)==1` -> Int:1) and A21b, its bilateral partner (`0.25` -> Int:0, which is what proves the slot returns what was STORED rather than a fixed value); A21c reassign reads the new value (the mutable-slot rule A20 pins for Str); A21d a Num and an Int package scalar coexisting in one program, which also exercises the mixed Add(Num,Int). t/base/num.t needs BOTH this slot and the float formatting, so it is NOT unblocked by this. gate-green 164->168; gap-declared unchanged at 21. Prior: perl5-son 12c1ed5: a match takes its SUBJECT from the stack or from $_, not from the op's targ unconditionally. Measured (perl 5.42), the subject reaches a match three ways and only one is the pad target: `$s =~ /re/` targ=1 flags=0x02 (lexical, IS the target); `$g =~ /re/` targ=0 flags=0x46 (package, PUSHED -- OPf_STACKED); `/re/` targ=0 flags=0x02 (unbound -- the subject is $_). _handle_match read targ unconditionally, so BOTH targ-less forms fell into _make_pad_or_field($cv, 0) and got a fabricated read of pad slot 0, emitted as LexicalAccess(varname: "$?0") -- a name belonging to no variable. It reached the LLVM backend unstamped and GAPped there, so the failure LOOKED like a missing type ("fix TypeInference so this node carries an explicit repr"); it was not. Stamping that node would have compiled a match against an uninitialized slot -- a silent wrong answer replacing a loud refusal, with the GAP message pointing at the wrong layer. FIX (producer, SoN/FromOptree.pm _handle_match): OPf_STACKED pops the pushed subject; targ != 0 keeps the existing pad path; otherwise the subject is $_, built as EntryDef(main, '_') -- the SAME node an explicit `$_ = ...` store builds, so the two hash-cons to one node and the read observes the store (measured: one EntryDef with both the Assign and the RegexMatch as consumers), inheriting its Str repr exactly as A19 describes for `our $g`. A runtime pattern on a pushed subject (`$g =~ $re`) puts TWO values on the stack and GAPs loudly rather than risking a silently swapped subject and matcher. Three new GREEN cases, all EXECUTING: regex.md R8 (`$_ = "test"; /^test/ ? 1 : 0` -> Int:1) and R8b, its bilateral partner (`$_ = "nope"` -> Int:0) -- the pair is what discriminates a real read of $_ from the fabricated slot-0 read, since an uninitialized slot does not match ^test either and R8's polarity alone passes against the bug; R9 (`our $g = "test"; $g =~ /^test/ ? 1 : 0` -> Int:1, the OPf_STACKED form). Unblocks t/base/pat.t, which compiles AS ITSELF and matches perl on stdout and exit status: tbase floor 2 -> 3, executable-gate floor 6 -> 7. gate-green 161->164; gap-declared unchanged at 21. Prior: perl5-son 2162f8e: a back-edge-less `enterloop` (nextop == lastop) is a lexical scope, not a loop. Every enterloop -- the opcode pair a bare `{ ... }` block AND a block-form `package`/`class Foo { ... }` declaration BOTH compile to -- was routed into the while-loop translator regardless of a back-edge; `_walk_loop_body` then accepted an in-block statement-modifier `and`/`or` as the loop's HEADER CONDITION, hoisting it to the top and dropping every statement after it as unreachable loop "body" -- a SILENT DROP with no GAP raised (`my $c=0; { print "first\n" if $c; print "after\n"; } print "end\n";` printed only "end", dropping "after") -- or, on the polarity where the guard is true, built a malformed loop graph that made `lli` die on SIGNAL 11. FIX (producer, perl5-son SoN/FromOptree.pm, `_translate_while_loop` call site): discriminate on `nextop == lastop` (both `leaveloop`, the same back-edge check `_is_postfix_while` already uses) and walk a back-edge-less enterloop's body INLINE as a lexical scope instead of dispatching it to the loop translator; the body then terminates on `leaveloop`, which the main walk already handles. Four new GREEN corpus cases, ALL EXECUTING (none GAP-declared -- a GAP-declared case is `pass()`ed without running its source and would pin nothing): control-flow.md T10 (`{ my $z = 5; print "b\n"; }` -> stdout b + Bool:1, a plain bare block, no branching); T11 (`package Foo { print "in\n" }` -> stdout in + Bool:1, the identical enterloop shape a block-form `package`/`class` declaration produces -- 159 of this project's own 166 lib/ files contain it); T12/T13 the bilateral pair proving BOTH failure modes closed over the identical source with only the guard's value flipped: T12 `my $c=0; { print "first\n" if $c; print "after\n"; } print "end\n"; 1` -> stdout after\nend\n + Int:1 (was: silent drop, printed only "end"); T13 `my $c=1; { same }` -> stdout first\nafter\nend\n + Int:1 (was: lli signal 11). gate-green 157->161; gap-declared unchanged at 21. Prior: perl5-son R1.0 effect-by-default for direct/method Calls: FromOptree::_handle_entersub only pinned a Call's control_in `if $void`, so a NON-void call (its result bound/used, e.g. `my $r = f()`) got NO control pin at all -- unreachable from Return, it was either dropped entirely by the producer's reachability walk (F4: `sub f { print "x"; 2 } my $r = f(); 3` printed nothing, not "x") or, when reachable via its value use, could float past a FOLLOWING effect and reorder it (F3: `sub f { print "c\n"; 2 } print "a\n"; my $r = f(); print "b\n"; $r;` printed a/b/c instead of a/c/b). FIX (producer, perl5-son SoN/FromOptree.pm _handle_entersub, both the direct-call and method-dispatch call sites): pin control_in unconditionally (void or not), advance the sim's control to the Call, and push its value only when non-void -- mirroring the existing void-print precedent. _place_call, now dead, is deleted. Corpus subs.md F13 (`sub f { print "x"; 2 } my $r = f(); 3` -> stdout x + Int:3, the unused-result case: like F9 but the call's OWN value is never read, only its effect matters). gate-green 156->157; gap-declared unchanged. Prior: Slice B Commit 2-print: _lower_call_direct now threads a callee's STRAIGHT-LINE Print-only control chain (Print -> ... -> Start, no Region/Loop/If/Assign) in program order instead of GAPping -- _collect_straight_line_effect_chain walks control_in collecting Print nodes (GAPping loudly on anything else, preserving Commit 1's guard for every other effect shape), and _lower_inlined_effects_then_value drives that chain through process_control_node inside the arg-bind frame BEFORE lowering the Return value, splicing the callee's prints onto the caller's control chain in program order. The load-bearing hazard: lower_value's cache is keyed by the node's STRING id, and each graph numbers nodes from its own factory, so a callee Print#N can collide with an unrelated caller Print#N and be served the caller's cached ref (silently re-dropping the callee's effect -- the exact bug this closes). Fixed by swapping the WHOLE cache to a fresh hash for the duration of the chain drive (mirrors the existing refaddr-keyed _arg_bind frame pattern) -- this also makes two-call-site inlining of the same effectful callee correct for free (each inline gets its own fresh cache, so the callee's print re-emits at both sites, matching perl running the sub body twice). Three new GREEN corpus cases: subs.md F9 (`sub f { print "x"; 2 } my $r = f(); $r` -> stdout x + Int:2, the ordered-print case, previously GAP-declared under Commit 1); F10 (caller print + inlined callee print, `stdout: callercallee`, the cache-collision proof -- caller and callee Print nodes DO collide by id in the real B::SoN-loaded graph, measured); F11 (the same effectful callee inlined at two call sites, `stdout: yy`, the two-call-site proof). One new GAP-declared case: F12 (a loop-effect callee -- Region on the control chain -- still GAPs cleanly, the parked loop-store shape, Commit 2-loop-store, is a separate slice). gate-green 153->156; gap-declared unchanged at 19 (F9 flipped GAP->GREEN, F12 added GAP). Prior: Slice B Commit 1: _lower_call_direct now GAPs loudly (does not silently drop the effect) when an inlined callee's Return.control_in is neither undef nor Start -- an effectful callee (print/store/loop on its control chain) previously had that effect silently dropped at inline time. GAP-declared cases never touch gate_green (they are corpus-skipped before the triple-contract legs run), so the floor is unchanged at 153; gap-declared count rises 18->19. Prior: Coerce(Int->Num) inbound-coercion before Divide. Perl `/` is always float division, so an Int operand of a Divide must be coerced to Num first. FIX (producer, perl5-son SoN/FromOptree.pm): at the plain OpMap Divide build site, each Int-stamped operand is wrapped in a Coerce(Int->Num) node (stamped Num) BEFORE the Divide is built; the wire serializer (SoN/Loader.pm _extract_fields) emits the Coerce from_repr/to_repr so the chalk loader rebuilds them instead of UNDEF, and the Num stamp rides %STAMP_TO_REPR to representation=Num so TypedInvariant's `Divide => Num` requirement is met and _lower_coerce sitofps exactly once. Corpus "Float division of two variables" flips its invariant leg GREEN (worklist 1->0). The TARGMY-Divide twin (`$x /= 2`) is out of scope. floor 148->153. Prior: INT operand in `eq`/`ne` string compare (t/base/num.t blocker, partial). Perl `eq` compares STRINGS, so an Int operand (`$a = 1; $a eq "1"`) is stringified to its decimal form first. FIX (Chalk-only): _str_compare_operand stringifies an Int StrEq/StrNe operand (t/base/num.t blocker, partial). Perl `eq` compares STRINGS, so an Int operand (`$a = 1; $a eq "1"`) is stringified to its decimal form first. FIX (Chalk-only): _str_compare_operand stringifies an Int StrEq/StrNe operand via _emit_int_to_str (the int-to-decimal renderer extracted from _lower_stringify so it is shared with interpolation's Stringify[Int]) into a length-tracked {ptr,len}, then the same length-guard + memcmp runs; a Num/aggregate operand still GAPs. Corpus L6d (`$a=1; $a eq "1"` -> 1) + L6e (mismatch `1 eq "2"` -> 0, and a negative int stringifies with its sign). This also lowers num.t's octal/hex/binary integer literal tests (0100/0x100/0b100 are Ints). num.t's NEXT blocker is FLOAT: a Num package-scalar store (`$a = 0.1`) and Num->Str formatting for `eq` -- a separate float subsystem. floor 146->148. Prior: THIRD WHOLE-FILE t/base-family PASS: t/cmd/elsif.t lowers end-to-end (lli==perl). Its last blocker: a Str constant shared across if/else arms (`if(C){print "x"}else{print "x"}` hash-conses to ONE Str Constant) had its GEP emitted branch-locally in the first arm, so the sibling arm's use was not dominated (lli "Instruction does not dominate all uses"). FIX (Chalk-only): the Str-const GEP is a pure pointer to a module global -> emit it in the ENTRY block (dominates every block), the same rule the Int/Boolean constant cases already use. Corpus D1e (`if($x==1){print "same"}else{print "same"} 1`). elsif.t now PASSES whole-file (three PASSes: if.t, cond.t, elsif.t). floor 145->146. Prior: positional `$_[N]` argument binding + call-result repr propagation (t/cmd/elsif.t drain, partial). THREE Chalk-only fixes: (1) _collect_positional_arg_reads recognizes a `$_[0]` Subscript (container Constant("_"), index Constant(0)) as a positional arg read, bound to the caller's arg like a `shift @_` (keyed by refaddr, consulted before _lower_subscript); single positional only, multiple `$_[N]` / mixed shift+subscript GAP. (2) _seed_direct_call_arg_reprs stamps a `$_[0]` read from the caller's arg repr (monomorphic, like the shift path) so the callee body types. (3) the call-stamping passes (_resolve_direct_calls + _seed_direct_call_arg_reprs) now iterate _all_graph_nodes (nodes + control-chain) so a Call embedded in an if CONDITION (`if (($x = foo(1)) == 1)`) -- absent from $g->nodes -- gets its result repr stamped, and a final _seed_and_propagate_reprs pass flows the now-typed Call into its `$x = foo()` Assign consumer. Corpus F8 (`sub f { $_[0] + 1 } f(10)` -> 11). elsif.t's NEXT blocker is a shared string-constant GEP that does not dominate all its branch uses (lli "Instruction does not dominate all uses"). floor 144->145. Prior: MULTI-EXIT VALUE MERGE lands: a mid-body `last if D` in a CONDITIONAL loop `while(C){ STMT; last if D } $x` where a slot rebound before the break is READ POST-LOOP. The loop exits via TWO paths -- header-false (C fails) OR the break (D true) -- which disagree on the slot value, needing a real exit Phi. The producer already builds it [header-Phi, break-value]; the backend GAPped ("loop-exit Region has N LIVE Phi consumer(s)"). FIX (Chalk-only): record each mid-body-last break arm's block label (_record_break_block into the loop ctx), then in the exit block emit `phi [header-Phi-value, %header], [break-point-value, %break-block]` per LIVE exit Phi (header input first, break inputs aligned to the exit Region's predecessor order). Both exit-value refs (the header Phi and the loop-body Add) are computed in the header block, which dominates the exit. Corpus T4d (`while($x<100){$x=$x+1; last if $x==3} $x` -> 3, break path; bilateral: break-not-taken exits header-false, also 3). The HEADLESS while(1) mid-body last (T4c) stays a GAP -- it needs headless-loop body discovery, separate. floor 143->144. Prior: SECOND WHOLE-FILE t/base PASS: t/base/cond.t lowers end-to-end (lli==perl, via Mode1Runner). Its last blocker was `==`/`!=` NUMERIC comparison of Str operands (`$x == $x` where $x is a string): _lower_icmp_int emitted `icmp i64` on the raw i8* ptrs. FIX (Chalk-only): when either operand is Num or Str, perl numifies both -> coerce each to a double (Int via sitofp, Str via @chalk_str_to_num leading-numeric, Num passthrough) and `fcmp` (ordered o* for </<=/>/>=/==, unordered une for !=). Both-Int keeps the i64 fast path unchanged. Corpus L9 (`"0"=="0"` -> 1), L9b (`" 3"=="3"` byte-unequal but numerically equal -> 1, proves numify not memcmp), L9c (`"0"!="1"` -> 1). floor 140->143. Prior: last-statement `&&`/`||` with a Boolean guard + a print arm now lowers -- the t/base/cond.t idiom `$x eq $x && (print ...)` / `$x ne $x || (print ...)` as the LAST statement (OPf_WANT=0, its value is the block return, NOT OPf_WANT_VOID). Unlike L5 (mid-body, trailing 1 -> control flow), the last-statement form is a value-returning And/Or over BOTH Boolean operands (a StrEq guard and a print's builtin::is_bool return). The backend rejected the Boolean LHS (only Int truthiness lowered). FIX (Chalk-only, no producer change): _lower_and/_lower_or accept a Boolean operand -- an i1 is already the branch condition (truthiness = identity, no icmp ne i64), and the merge phi takes the operands' shared repr (Boolean && Boolean -> i1 phi); the loader stamps And/Or with the operands' common repr ('same' rule -- the result IS one operand) so the Return epilogue formats Bool:1. Corpus L5d (`&&`, eq-guard true, arm fires -> stdout y + Bool:1) + L5e (`||`, ne-guard false, arm fires -> stdout y + Bool:1). The eq/ne HALF of cond.t now passes end-to-end; the file's remaining blocker is `==`/`!=` numeric comparison of a Str package scalar (`'0' == '0'` needs a Str->Num coercion before NumEq), a distinct feature. floor 138->140. Prior: FIRST WHOLE-FILE t/base PASS: t/base/if.t lowers end-to-end (lli==perl, via Mode1Runner). Root fix: a scalar-context print in an if/else arm (a last-statement if/else, WANT=0, whose Boolean return is the block value) was NOT recognized as a statement effect -- so the value-context path left BOTH arm prints unguarded on shared control and BOTH fired (a silent miscompile: the sub printed both arms). _arm_has_void_call now treats a print as a control-flow-requiring effect in ANY context (not just OPf_WANT_VOID), so each print is control-pinned to its own arm Proj and only the taken arm fires. Corpus D1c/D1d pin the StrEq/StrNe-guard if.t idiom (bilateral: eq-guard true-arm, ne-guard else-arm). LATENT follow-up (does NOT affect if.t, which strips the epilogue): a WANT=0 last-statement if/else with print arms returns the pre-if value, not the taken print's Boolean -- a return-value divergence, filed. Producer perl5-son pu. floor 136->138. Str package globals: A19 our $g=qq{hi} + A20 Str-global reassign. A Str package scalar is TWO mutable module slots (@pkg_<s>_<v>_ptr i8*, _len i64); the producer stamps the EntryDef with the RHS repr (Str vs Int), store/read hash-cons to one node so the read inherits it; backend store/load both slots + re-registers the loaded ptr len. Producer perl5-son pu (stash-store RHS-repr stamp). floor 134->136. round-2 t/base blockers flipped GREEN: T6 mid-body last (extra exit-Region predecessor), T7 next (reframed as if(!C){rest}), T9 stmt-modifier-in-arm, F5/F6 direct-call-with-args (SSA arg-binding during inline; the t/op is/ok unlocker), A16/A17/A18 package-var read+store (fixed a latent dropped-store miscompile; module i64 global). T8 (value-ctx ternary into element store) remains a declared GAP. Also fixed a loader topo bug (a merge-Phi Region emitted after its Phi lost its region). Producer: perl5-son pu. floor 126->134. the 6 t/base blocker GAPs are now GREEN: T1 list-context ternary (print $c ? "y" : "n" via a TernaryExpr over Str branches -- select ptr + len), T2 die-in-branch-arm (die lowers to an Unwind -> exit+unreachable; taken-die aborts exit 255, not-taken returns the other arm), T3 cond_expr-in-loop-body (dispatch to _handle_cond_expr from the loop-body walk), T4 last-in-loop-body (head-of-body last if hoisted as a negated loop header), L6 StrEq / L7 StrNe (length-guard + memcmp byte compare). Producer: perl5-son pu. floor 116->126. t/ blocker corpus: 6 GAP-declared cases pin the measured t/base blockers (T1 list-context ternary, T2 die-in-branch-arm, T3 cond_expr-in-loop-body, T4 last-in-loop-body, L6 StrEq, L7 StrNe) as regression-locked boundary markers that flip GAP->GREEN as each feature lands, plus 2 GREEN near-misses whose SIMPLE form already lowers (T5 direct no-arg named-sub call -> Int:42; L8 void call in an `and` arm -> stdout y + Int:1) -- the t/ files hit harder variants (Test::More `is` with no callee graph; an `and` arm mixing a void call with a scalar rebind) that still GAP. floor 114 -> 116. Prior: side-effecting loop condition lands: a `while` CONDITION that mutates a pad slot (`while ($i-- > 0)`) runs its mutation on the failing (N+1th) evaluation too, so the post-loop read must observe the AT-EXIT value, not the header Phi. The producer's two-phase loop translation now scouts the CONDITION segment for pad rebinds and, post-loop, binds each condition-mutated slot to its Phi back-edge (the value after the failing pass) instead of the header Phi; the LLVM backend pre-lowers such a back-edge in the loop header (identified by its post-loop consumer beyond its own Phi) so it dominates the exit. A condition that also STORES to memory still GAPs loudly. Two GREEN cases: D2d `my $i=3; while ($i-- > 0) {} $i` -> Int:-1 (the failing `$i-- > 0` decrements $i to -1); D2e `my $n=3; my $t=0; $t=$t+$n while $n-- > 0; $t` -> Int:3 (postfix, no pre-eval leak into the Phi init). Producer: perl5-son pu. floor 112 -> 114 (zhi 019f29ed). Prior: void print inside an if/else block body lands: `if ($c) { print "a\n" } else { print "b\n" }` in VOID context runs the taken arm for its print SIDE EFFECT. _handle_cond_expr only built real control flow (If + Proj + Region) when an arm STORED to an element or a class field; a void-print / void-call arm rebinds no pad slot, so it fell through to the pad-rebind merge path -- which merges nothing and left BOTH Print nodes unpinned so NEITHER fired (a silent effect drop). FIX: the $mem_branch gate now also fires when either arm has a void call/print (the same _arm_has_void_call predicate the &&/|| single-arm case uses, I7), routing the if/else through the shared control-flow block so each arm walks on its own Proj -- _handle_print control-pins its Print to that Proj and merge() Regions the arms. An `if` statement is always void (WANT 0/1), so this touches only the void path. Three GREEN cases: D1a `my $c=1; if ($c){print "a\n"}else{print "b\n"} 1` (true arm fires) -> stdout a\n + Int:1; D1b `my $c=0; ...` (else arm fires) -> stdout b\n + Int:1 (each Print pinned to its own arm's Proj -- bilateral proof the merge is genuine control flow, not a both-arms walk); D3f `for my $i (1..2){print "x\n"} 1` (loop-body void print, already green -- an acceptance guard that the loop-body effect path stays green alongside the if/else fix) -> stdout x\nx\n + Int:1. Producer: perl5-son pu cc0f4d0. floor 109 -> 112 (zhi I8). Prior: void print in a logical short-circuit arm lands: `EXPR && (print ...)` / `EXPR || (print ...)` in VOID context evaluates its RHS arm for the print's SIDE EFFECT, not its value. The producer previously modelled the arm as a discarded value and DROPPED the print (the arm collapsed to a value-returning And/Or). FIX: _arm_has_void_call now recognizes a void `print` (OPf_WANT_VOID) as a statement-effect arm exactly like a void entersub, so the and/or branch builds real control flow -- an If + Proj -- and merge() Regions the control-pinned Print onto the taken arm. Three bilateral GREEN cases: L5 `my $x=1; $x==$x && (print "y\n"); 1` (true guard, arm fires) -> stdout y\n + Int:1; L5b `$x!=$x && (print "y\n"); 1` (false guard, && short-circuits, arm SKIPPED) -> just Int:1; L5c `$x!=$x || (print "y\n"); 1` (|| fires the arm when the left is false, body on the FALSE Proj matching the unless polarity) -> stdout y\n + Int:1. The Print is control-dependent on the guard's Proj so it emits only when the arm is taken. floor 106 -> 109 (zhi I7). Prior: Stringify[Int]->Str coercion lands: in Chalk "ok $n" is COERCION not interpolation -- the producer wraps a non-Str operand of an interpolation Concat in a Stringify (Int->Str), and the LLVM backend renders it via an int-to-decimal loop (no libc) that records the RUNTIME digit-count length in _str_len_table so the Concat/print/return-epilogue slices exactly len bytes. Four GREEN cases: S9 `my $n=3; "ok $n"` -> Str:ok 3; S10 `my $n=-5; "val $n"` -> Str:val -5 (the sign is in the length -- do-while renders the magnitude then prepends '-'); S11 `my $n=0; "val $n"` -> Str:val 0 (do-while emits one '0'; a divide-until-zero loop would emit none); S12 `my $n=3; print "ok $n\\n"; 1` -> stdout ok 3\\n + Int:1 (I2's Print over the coerced Concat). A lone `"$n"` degenerates to the number itself in perl (oracle tags it Int), so the Str cases carry surrounding literal text to force a genuine Str face. floor 102 -> 106 (zhi I6). Prior: the Print statement effect + _lower_print land: print emits its list args to stdout runtime-free -- a Str arg via printf("%.*s", len, ptr) from the tracked _str_len_table, an Int arg via printf("%d") on the truncated i64, both BEFORE the return-value epilogue (the Print printf lands in @main's control-chain instructions, which precede the epilogue). Four GREEN print cases: bare `print "hi\n"; 1` -> hi\nInt:1; a mixed list `print "ok ", 1, "\n"; 1` -> ok 1\nInt:1; two ordered prints `print "a\n"; print "b\n"; 1` -> a\nb\nInt:1 (each is a distinct statement effect with per-call identity in %STATEMENT_EFFECT_OPS, threaded on the control chain in program order); and print-as-value `my $ok = print "x\n"; $ok` -> x\nBool:1 (print returns a genuine builtin::is_bool boolean, so the Print node's repr is Boolean, not Int -- the loader seeds it). The explicit-filehandle form `print STDOUT ... / print $fh ...` sets OPf_STACKED and is a LOUD producer GAP (the runtime-free backend writes only to stdout; honoring a handle would misroute), corpus-declared GAP not a silent miscompile. floor 98 -> 102 (zhi I2). Prior: regex R7 negated match !~ pins the already-lowering Not(RegexMatch) path -- Perl compiles !~ to match wrapped in a not op (no distinct notmatch op), so the producer emits Not(RegexMatch(...)) and the negation rides on the existing RegexMatch matcher + the runtime-free Not arm (an i1 xor); no dedicated NotMatch lowering exists or is needed (the NotMatch node type is never produced). Bilateral against R1: R7 uses a pattern that DOES match so the negation flips a real match to false (zhi 019eb073 NotMatch line item). Prior: classes foreach over an arrayref field (for my $x ($items->@*){$s+=$x} -> 60) -- the #1 Phase-5 lib/ blocker (28 methods) lowers end-to-end: the loop-carried accumulator's back-edge (Add($s_phi, deferred-element-Subscript)) no longer GAPs at the loop-Phi stamp check -- a numeric-accumulator recurrence keeps its init stamp (the fixpoint no-op) and the loader types the element (zhi 019f6198). Plus the arrayref-field element read (field $items=[10,20,30]; $items->[0] -> 10) -- the producer emits an aggregate field default as an ArrayRef graph, the loader lifts the field type + element type, the backend reads the boxed i8* payload (zhi 019f61ad). Plus D3e element-indexed loop accumulator (for my $i (0..$#a){$s+=$a[$i]}) -- the #2 real-lib loop pattern; a DYNAMIC-index rvalue element read is stamped with the container element type (so the loop-carried back-edge is stamped), while a LITERAL index stays unstamped to preserve the OOB->Slot analysis (ref R9). Plus the foreach family: D3a foreach over a range with a RUNTIME high bound (for my $i (0..$n)/(0..$#a)) -- NumGt(Add(high,1), i_phi), the #1 Phase-5 lib/ blocker (28 methods); D3a2 $#a array last-index is Length-1 not Length (a pre-existing silent off-by-one av2arylen bug, exposed once 0..$#a could lower); D3b/D3c foreach over a lexical array (iterator = Subscript(arr,i), post-loop length intact via the store-back RMW heuristic); D3d iterator-write aliasing GAP; runtime LOW bound (for $lo..$hi) GAPs cleanly. for/foreach are aliases. zhi 019f5da9, gap-declared 13)});

# T2'S SHARE, RATCHETED AS THE GATE IS: gate-green cases T2 lowered itself, not
# the fallback (lower_program's $PATH, on the pipeline's unit). "A fallback each
# slice shrinks" (perigrin) is this number rising; it must never fall. Raise it
# as slices land. (186 of 209 gate-green, 2026-11-08; 198 units T2 took.)
cmp_ok($tally{t2_gate_green}, q{>=}, 213, q{T2 gate-green floor (213, raised from 202 2026-11-11: regexes as graphs -- matches, s///, split, tr, qr values. 202 raised from 196 2026-11-11: T2 lists, caller, substr, index, exit, print STDERR. 196 raised from 193 2026-11-08 (from 186 earlier that day): T2's share of gate-green; raise it as T2 grows, never lower it)});

done_testing();
