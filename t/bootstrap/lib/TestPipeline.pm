# ABOUTME: Shared test utilities for building the full Earley + semantic action pipeline.
# ABOUTME: Exports helpers to construct parser, parse BNF text, and extract IR for testing.
use 5.42.0;
use utf8;

package TestPipeline;

# (perl's own lexical import, which B::SoN and T2 compile)
sub import ( $class, @names ) {
    my %sub = (
        build_parser => \&build_parser, parse_ir => \&parse_ir, bnf_text => \&bnf_text,
        full_pipeline => \&full_pipeline, optimized_pipeline => \&optimized_pipeline,
        grammars_match => \&grammars_match, perl_bnf_text => \&perl_bnf_text, perl_pipeline => \&perl_pipeline,
        build_perl_recognizer => \&build_perl_recognizer, build_perl_ir_parser => \&build_perl_ir_parser,
        parse_perl_source => \&parse_perl_source,
        typed_perl_grammar => \&typed_perl_grammar, build_typed_perl_parser => \&build_typed_perl_parser,
        parse_declarations => \&parse_declarations,
    );
    no warnings 'experimental::builtin';
    builtin::export_lexically( $_ => $sub{$_} // die "$_ is not exported by $class" ) for @names;
    return;
}

use Chalk::Bootstrap::Earley;
use Chalk::Bootstrap::Semiring::FilterComposite;
use Chalk::Bootstrap::Semiring::Boolean;
use Chalk::Bootstrap::Semiring::SemanticAction;
use Chalk::Grammar::BNF::Actions;
use Chalk::Bootstrap::Desugar;
use Chalk::Grammar::BNF;
use Chalk::IR::NodeFactory;
use Chalk::Bootstrap::Optimizer;
use Chalk::Bootstrap::Semiring::Precedence;
use Chalk::Bootstrap::Semiring::TypeInference;
use Chalk::Grammar::Perl::PrecedenceTable;
use Chalk::Grammar::Perl::KeywordTable;
use Chalk::Grammar::Perl::TypeLibrary;
use Chalk::Bootstrap::Semiring::Structural;
use Chalk::Bootstrap::Perl::Actions;
use Chalk::Bootstrap::TypedPerl::Actions;
use Chalk::Grammar::TypedPerl;
use Chalk::MOP;
use Chalk::Bootstrap::BNF::Target::Perl;

# Returns the canonical 10-rule BNF meta-grammar as a string
sub bnf_text {
    return <<'BNF';
Grammar ::= /(?:\s|#[^\n]*)*/ Rule+ ;
Rule ::= Identifier /(?:\s|#[^\n]*)*/ /::=/ /(?:\s|#[^\n]*)*/ Alternatives /(?:\s|#[^\n]*)*/ /;/ /(?:\s|#[^\n]*)*/ ;
Alternatives ::= Sequence /(?:\s|#[^\n]*)*/ /\|/ /(?:\s|#[^\n]*)*/ Alternatives | Sequence ;
Sequence ::= Element /(?:\s|#[^\n]*)+/ Sequence | Element ;
Element ::= Atom Quantifier? ;
Atom ::= Identifier | InlineRegex ;
Quantifier ::= /\*/ | /\+/ | /\?/ ;
Comment ::= /#[^\n]*/ ;
Identifier ::= /[A-Za-z_][A-Za-z_0-9]*/ ;
InlineRegex ::= /\/(?:[^\/\\]|\\.)*\// ;
BNF
}

# Builds the full Earley parser with composite semiring and desugared BNF grammar
sub build_parser {
    my $grammar = Chalk::Grammar::BNF::grammar();
    my $desugared = Chalk::Bootstrap::Desugar::desugar_grammar($grammar);

    my $bool_sr = Chalk::Bootstrap::Semiring::Boolean->new();
    my $actions = Chalk::Grammar::BNF::Actions->new();
    my $sem_sr = Chalk::Bootstrap::Semiring::SemanticAction->new(
        actions => $actions,
    );

    my $comp_sr = Chalk::Bootstrap::Semiring::FilterComposite->new(
        semirings => [$bool_sr, $sem_sr],
    );

    return Chalk::Bootstrap::Earley->new(
        grammar  => $desugared,
        semiring => $comp_sr,
    );
}

# Parses input and extracts the IR (semantic value).
# Returns undef if parse fails.
# parse_value now returns a single Context (unified interface from #706).
sub parse_ir {
    my ($parser, $input) = @_;
    my $result = $parser->parse_value($input);
    return undef unless defined $result;
    # Result is a Context: check is_zero flag then extract IR from focus
    return undef if $result->is_zero();
    return $result->extract();
}

# Convenience function: builds parser, parses BNF text, returns IR
sub full_pipeline {
    my $parser = build_parser();
    return parse_ir($parser, bnf_text());
}

# Convenience function: full pipeline returning grammar data.
# Grammar::Rule objects are direct data model objects, not IR nodes,
# so no IR optimizer passes apply to them.
sub optimized_pipeline {
    return full_pipeline();
}

# Returns the 65-rule Perl grammar as BNF text (reads from docs/chalk-bootstrap.bnf)
sub perl_bnf_text {
    my $bnf_file = 'docs/chalk-bootstrap.bnf';
    open my $fh, '<:utf8', $bnf_file or die "Cannot read $bnf_file: $!";
    local $/;
    return <$fh>;
}

# Convenience function: builds parser, parses Perl BNF, returns IR
sub perl_pipeline {
    my $parser = build_parser();
    return parse_ir($parser, perl_bnf_text());
}

# Reorder grammar rules so the given start symbol is first.
# Returns the original grammar arrayref if no start option given.
my sub _reorder_grammar($grammar, %opts) {
    return $grammar unless defined $opts{start};

    my $start = $opts{start};
    my @reordered;
    my $found = false;
    for my $rule ($grammar->@*) {
        if (!$found && $rule->name() eq $start) {
            unshift @reordered, $rule;
            $found = true;
        } else {
            push @reordered, $rule;
        }
    }
    die "Start rule '$start' not found in grammar" unless $found;
    return \@reordered;
}

# Builds a 5-ary FilterComposite Earley parser with the given actions object.
# FilterComposite: [Boolean, Precedence, TypeInference, Structural, SemanticAction]
my sub _build_perl_parser_with_actions($grammar, $actions, %opts) {
    my $ordered = _reorder_grammar($grammar, %opts);
    my $desugared = Chalk::Bootstrap::Desugar::desugar_grammar($ordered);

    my $bool_sr = Chalk::Bootstrap::Semiring::Boolean->new();
    my $prec_sr = Chalk::Bootstrap::Semiring::Precedence->new(
        lookup => \&Chalk::Grammar::Perl::PrecedenceTable::lookup,
    );
    my $type_sr = Chalk::Bootstrap::Semiring::TypeInference->new(
        keyword_check  => \&Chalk::Grammar::Perl::KeywordTable::is_keyword,
        builtin_lookup => \&Chalk::Grammar::Perl::TypeLibrary::get_builtin,
    );
    my $struct_sr = Chalk::Bootstrap::Semiring::Structural->new();
    my $sem_sr = Chalk::Bootstrap::Semiring::SemanticAction->new(
        actions => $actions,
    );

    my $mop = Chalk::MOP->new;
    Chalk::Bootstrap::Semiring::SemanticAction::set_mop($mop);

    my $comp_sr = Chalk::Bootstrap::Semiring::FilterComposite->new(
        semirings => [$bool_sr, $prec_sr, $type_sr, $struct_sr, $sem_sr],
    );

    # The code inside a double-quoted string (`"$x[$i - 1]"`) is read by the
    # same grammar from its Expression rule, through the same actions,
    # by a second Earley parser built when first needed.
    if ($actions->can('set_expression_parser')) {
        my $sub_parser;
        $actions->set_expression_parser(sub ($text) {
            $sub_parser //= Chalk::Bootstrap::Earley->new(
                grammar  => Chalk::Bootstrap::Desugar::desugar_grammar(
                    _reorder_grammar($grammar, start => 'Expression')),
                semiring => Chalk::Bootstrap::Semiring::FilterComposite->new(
                    semirings => [
                        Chalk::Bootstrap::Semiring::Boolean->new(),
                        Chalk::Bootstrap::Semiring::Precedence->new(
                            lookup => \&Chalk::Grammar::Perl::PrecedenceTable::lookup),
                        Chalk::Bootstrap::Semiring::TypeInference->new(
                            keyword_check  => \&Chalk::Grammar::Perl::KeywordTable::is_keyword,
                            builtin_lookup => \&Chalk::Grammar::Perl::TypeLibrary::get_builtin),
                        Chalk::Bootstrap::Semiring::Structural->new(),
                        Chalk::Bootstrap::Semiring::SemanticAction->new(actions => $actions),
                    ]),
            );
            return Chalk::Bootstrap::Semiring::SemanticAction::preserving_action_state(sub {
                my $sr = $sub_parser->semiring;
                $sr->flush_tie_log();
                my $r = $sub_parser->parse_value($text);
                return undef if !defined $r || $r->is_zero();
                die "GAP: the code `$text` in a double-quoted string has more than one reading\n"
                    if $sr->tie_log()->@* || ($r->can('is_ambiguous') && $r->is_ambiguous());
                my $node = $r->extract();
                return builtin::blessed($node) && $node isa Chalk::IR::Node ? $node : undef;
            });
        });
    }

    return Chalk::Bootstrap::Earley->new(
        grammar  => $desugared,
        semiring => $comp_sr,
    );
}

# Builds a Boolean recognizer from the generated Perl grammar IR.
# Accepts optional start => 'RuleName' to select the start symbol.
# Without start, uses the first rule in the grammar array (Earley default).
sub build_perl_recognizer {
    my ($grammar, %opts) = @_;
    my $ordered = _reorder_grammar($grammar, %opts);
    my $desugared = Chalk::Bootstrap::Desugar::desugar_grammar($ordered);
    my $bool_sr = Chalk::Bootstrap::Semiring::Boolean->new();
    return Chalk::Bootstrap::Earley->new(
        grammar  => $desugared,
        semiring => $bool_sr,
    );
}

# Builds a FilterComposite(Boolean, Precedence, TypeInference, Structural, SemanticAction(Perl::Actions))
# parser from the generated Perl grammar IR. Accepts optional start => 'RuleName'.
# Result is a unified Context; annotation slots: precedence, type, structural, cfg.
sub build_perl_ir_parser {
    my ($grammar, %opts) = @_;
    return _build_perl_parser_with_actions(
        $grammar, Chalk::Bootstrap::Perl::Actions->new(), %opts,
    );
}

# The Typed Perl grammar: the Perl one with docs/chalk-typed-perl.bnf on top.
my $_typed_perl_grammar;
sub typed_perl_grammar () {
    return $_typed_perl_grammar if $_typed_perl_grammar;
    my $file = 'docs/chalk-typed-perl.bnf';
    open my $fh, '<:utf8', $file or die "Cannot read $file: $!";
    my $text  = do { local $/; <$fh> };
    my $added = parse_ir( build_parser(), $text ) // die "$file does not parse\n";
    my $code = Chalk::Bootstrap::BNF::Target::Perl->new->generate(
        Chalk::Grammar::TypedPerl::extend( perl_pipeline(), $added ) );
    $code =~ s/Chalk::Grammar::BNF::Generated/Chalk::Grammar::TypedPerl::Generated/g;
    eval $code;
    die "the generated Typed Perl grammar: $@" if $@;
    return $_typed_perl_grammar = Chalk::Grammar::TypedPerl::Generated::grammar();
}

sub build_typed_perl_parser () {
    return _build_perl_parser_with_actions(
        typed_perl_grammar(), Chalk::Bootstrap::TypedPerl::Actions->new, start => 'Program' );
}

# The declarations of a .tpm file's source, by a parser of build_typed_perl_parser.
sub parse_declarations ( $parser, $source ) {
    $parser->semiring->flush_tie_log;
    $parser->semiring->reset_cache;
    return Chalk::Grammar::TypedPerl::declarations( $parser->parse_value($source) );
}

# Parse a Perl source string through the full pipeline.
# Returns ($ir, $sa, $ctx) — the IR root, the SemanticAction semiring
# instance, and the parse-root Context (whose ->mop accessor returns
# the MOP that SemanticAction::set_mop installed, post-Phase-7c-proper
# propagation fix).
#
# Uses the MOP already installed via SemanticAction::set_mop rather than
# creating a new one, so the caller's pre-installed MOP is preserved.
#
# Caches the generated grammar across calls in the same process.
my $_cached_perl_grammar;
sub parse_perl_source ($source) {
    unless (defined $_cached_perl_grammar) {
        my $raw_ir = perl_pipeline();
        die "perl_pipeline returned undef" unless defined $raw_ir;
        my $bnf_target = Chalk::Bootstrap::BNF::Target::Perl->new();
        my $generated = $bnf_target->generate($raw_ir);
        $generated =~ s/Chalk::Grammar::BNF::Generated/Chalk::Grammar::Perl::ParsePerlSourceHelper/g;
        eval $generated;
        die "generated grammar eval failed: $@" if $@;
        $_cached_perl_grammar = Chalk::Grammar::Perl::ParsePerlSourceHelper::grammar();
    }

    # Build the parser components inline, preserving the caller-installed MOP
    # rather than replacing it (as build_perl_ir_parser does).
    my $ordered   = _reorder_grammar($_cached_perl_grammar, start => 'Program');
    my $desugared = Chalk::Bootstrap::Desugar::desugar_grammar($ordered);

    my $bool_sr = Chalk::Bootstrap::Semiring::Boolean->new();
    my $prec_sr = Chalk::Bootstrap::Semiring::Precedence->new(
        lookup => \&Chalk::Grammar::Perl::PrecedenceTable::lookup,
    );
    my $type_sr = Chalk::Bootstrap::Semiring::TypeInference->new(
        keyword_check  => \&Chalk::Grammar::Perl::KeywordTable::is_keyword,
        builtin_lookup => \&Chalk::Grammar::Perl::TypeLibrary::get_builtin,
    );
    my $struct_sr = Chalk::Bootstrap::Semiring::Structural->new();
    my $sem_sr = Chalk::Bootstrap::Semiring::SemanticAction->new(
        actions => Chalk::Bootstrap::Perl::Actions->new(),
    );

    my $comp_sr = Chalk::Bootstrap::Semiring::FilterComposite->new(
        semirings => [$bool_sr, $prec_sr, $type_sr, $struct_sr, $sem_sr],
    );
    $comp_sr->reset_cache();

    my $parser = Chalk::Bootstrap::Earley->new(
        grammar  => $desugared,
        semiring => $comp_sr,
    );

    my $ctx = $parser->parse_value($source);
    return unless defined $ctx;
    my $ir = $ctx->extract();
    my $sa = $comp_sr->semirings()->[-1];

    return ($ir, $sa, $ctx);
}

# Compare two grammars structurally (rule names, alternatives, symbols)
# Returns true if they match, false otherwise
sub grammars_match {
    my ($gen_grammar, $ref_grammar) = @_;
    return false unless scalar($gen_grammar->@*) == scalar($ref_grammar->@*);

    for my $i (0 .. $#{$ref_grammar}) {
        my $gen = $gen_grammar->[$i];
        my $ref = $ref_grammar->[$i];
        return false if $gen->name() ne $ref->name();
        return false if $gen->alternative_count() != $ref->alternative_count();

        for my $j (0 .. $#{$ref->expressions()}) {
            my $gen_alt = $gen->expressions()->[$j];
            my $ref_alt = $ref->expressions()->[$j];
            return false if scalar($gen_alt->@*) != scalar($ref_alt->@*);

            for my $k (0 .. $#{$ref_alt}) {
                my $gs = $gen_alt->[$k];
                my $rs = $ref_alt->[$k];
                return false if $gs->type() ne $rs->type()
                    || $gs->value() ne $rs->value()
                    || ($gs->quantifier() // '') ne ($rs->quantifier() // '');
            }
        }
    }
    return true;
}

1;
