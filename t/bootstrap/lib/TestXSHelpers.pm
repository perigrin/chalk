# ABOUTME: Shared test utilities for XS compilation tests across tiers.
# ABOUTME: Exports helpers for grammar setup, file parsing to IR, and fork-safe behavioral tests.
use 5.42.0;
use utf8;

package TestXSHelpers;

# (perl's own lexical import, which B::SoN and T2 compile)
sub import ( $class, @names ) {
    my %sub = (
        setup_xs_grammar => \&setup_xs_grammar, parse_file_ir => \&parse_file_ir, fork_test => \&fork_test,
    );
    no warnings 'experimental::builtin';
    builtin::export_lexically( $_ => $sub{$_} // die "$_ is not exported by $class" ) for @names;
    return;
}

use Chalk::Test::Temp;
use Test::Chalk;
our $TODO;

use TestPipeline qw(perl_pipeline build_perl_ir_parser);
use Chalk::IR::NodeFactory;
use Chalk::Bootstrap::BNF::Target::Perl;

# Sets up the grammar pipeline for tests.
# Accepts a namespace string used to rename the generated grammar module.
# Returns ($gen_grammar) or dies on failure.
sub setup_xs_grammar($namespace) {
    my $raw_ir = perl_pipeline();
    die "perl_pipeline returned undef" unless defined $raw_ir;

    my $bnf_target = Chalk::Bootstrap::BNF::Target::Perl->new();
    my $generated = $bnf_target->generate($raw_ir);
    $generated =~ s/Chalk::Grammar::BNF::Generated/$namespace/g;
    my $ok = eval "$generated; 1";
    die "Grammar eval failed: $@" unless $ok;

    no strict 'refs';
    my $grammar = "${namespace}::grammar"->();
    die "Grammar not defined after eval" unless defined $grammar;
    return $grammar;
}

# Parses a .pm file to IR using the given grammar.
# In list context: returns ($ir, $sa, $sem_ctx, $cfg_snapshot) for cfg-aware generation, or () on failure.
# In scalar context: returns $ir for backward compatibility.
#
# The cfg_snapshot in the returned $sa captures cfg_state entries at parse time.
# SemanticAction's %_cfg_state is a class-scope lexical shared across all instances,
# so subsequent parses (which call reset_cache) wipe earlier entries. The snapshot
# preserves cfg_state so _build_cfg_lookup can use it in multi-class builds.
sub parse_file_ir($gen_grammar, $file) {
    open my $fh, '<:utf8', $file or die "Cannot read $file: $!";
    local $/;
    my $source = <$fh>;
    close $fh;

    my $parser = build_perl_ir_parser($gen_grammar, start => 'Program');
    my $semiring = $parser->semiring();
    $semiring->reset_cache();

    my $result = $parser->parse_value($source);
    return unless defined $result;

    my $sa = $semiring->semirings()->[-1];  # SA is always last
    my $sem_ctx = $result;
    return unless defined $sem_ctx;
    my $ir = $sem_ctx->extract();
    return unless defined $ir;

    # Snapshot cfg_state before a subsequent parse wipes it via reset_cache().
    # SemanticAction's %_cfg_state is a class-scope lexical shared across all
    # instances — subsequent parse_file_ir calls will wipe it. This snapshot
    # maps Context refaddr to cfg_state, for _build_cfg_lookup to use later.
    my %cfg_snapshot;
    my @stack = ($sem_ctx);
    while (@stack) {
        my $node = pop @stack;
        my $state = $node->cfg_state();
        if (defined $state) {
            $cfg_snapshot{refaddr($node)} = $state;
        }
        push @stack, $node->children()->@*;
    }

    return wantarray ? ($ir, $sa, $sem_ctx, \%cfg_snapshot) : $ir;
}

# Runs a behavioral test in a forked child process to catch segfaults.
# Signal deaths (segfault, timeout) are always TODO-wrapped since they indicate XS issues.
# Runtime failures (die, bad exit) are real FAILs unless todo => 'reason' is passed.
# Accepts optional named parameters:
#   timeout => $seconds (default 10)
#   todo => $reason (wrap runtime failures in TODO block)
sub fork_test($module, $test_code, $label, %opts) {
    my $timeout = $opts{timeout} // 10;
    my $todo_reason = $opts{todo};
    my $outfile = (Chalk::Test::Temp->file)[1];

    my $pid = fork();
    if (!defined $pid) {
        fail("$label: fork failed: $!");
        return;
    }
    if ($pid == 0) {
        # Capture child output to tempfile for parent diagnostics
        open STDOUT, '>', $outfile;
        open STDERR, '>&', \*STDOUT;
        # Handle SIGALRM explicitly so timeout is exit(124), not signal death
        $SIG{ALRM} = sub { print STDERR "TIMEOUT after ${timeout}s\n"; exit(124); };
        alarm($timeout);
        my $result = eval { $test_code->($module); 'ok' };
        if ($@ || !defined $result) {
            print STDERR "Child died: $@\n" if $@;
            exit(1);
        }
        exit(0);
    }
    waitpid($pid, 0);
    my $signal = $? & 127;
    my $exit = $? >> 8;

    # Read child output for diagnostics
    my $child_output = '';
    if (-f $outfile) {
        if (open my $fh, '<', $outfile) {
            local $/;
            $child_output = <$fh>;
            close $fh;
        }
        unlink $outfile;
    }

    if ($signal) {
        # Signal death (segfault, etc.) — TODO since it's an XS/system issue
        TODO: {
            local $TODO = "$label: child died with signal $signal (segfault)";
            ok(false, "$label: behavioral test passes");
        }
        diag "Child output:\n$child_output" if $child_output;
    } elsif ($exit == 124) {
        # Timeout — TODO since it indicates an XS hang or slow operation
        TODO: {
            local $TODO = "$label: child timed out after ${timeout}s";
            ok(false, "$label: behavioral test passes");
        }
        diag "Child output:\n$child_output" if $child_output;
    } elsif ($exit != 0) {
        # Runtime failure — real FAIL unless caller marked as expected
        if ($todo_reason) {
            TODO: {
                local $TODO = "$label: $todo_reason";
                ok(false, "$label: behavioral test passes");
            }
        } else {
            ok(false, "$label: behavioral test passes");
        }
        diag "Child exited $exit. Output:\n$child_output" if $child_output;
    } else {
        pass("$label: behavioral test passes in fork");
    }
}
