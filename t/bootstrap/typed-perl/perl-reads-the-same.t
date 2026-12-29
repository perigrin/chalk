# ABOUTME: What Typed Perl adds changes no reading of Perl: files of Chalk's lib give the same tree
# ABOUTME: with the Perl grammar and with the Typed Perl grammar on top of it, and no second reading.
use 5.42.0;
use utf8;
use lib 'lib', 't/lib', 't/bootstrap/lib';
use Test::Chalk;
use TestPipeline qw(perl_pipeline build_perl_ir_parser build_typed_perl_parser typed_perl_grammar);
use Chalk::Bootstrap::BNF::Target::Perl;

my $code = Chalk::Bootstrap::BNF::Target::Perl->new->generate( perl_pipeline() );
$code =~ s/Chalk::Grammar::BNF::Generated/Chalk::Grammar::Perl::ReadsTheSame/g;
eval $code;
die $@ if $@;
my $grammar = Chalk::Grammar::Perl::ReadsTheSame::grammar();

# Every rule of Perl's has its own alternatives first, unchanged, in the typed grammar.
my %typed = map { $_->name => $_ } typed_perl_grammar()->@*;
for my $rule ( $grammar->@* ) {
    my @own  = map { join ' ', map { $_->to_string } $_->@* } $rule->expressions->@*;
    my @both = map { join ' ', map { $_->to_string } $_->@* } $typed{ $rule->name }->expressions->@*;
    is_deeply( [ @both[ 0 .. $#own ] ], \@own, 'its own alternatives, first: ' . $rule->name );
}

# The tree as text: each completed rule, what it covers, and what is in it.
my sub tree ($context) {
    my ( $text, @stack ) = ('');
    push @stack, [ $context, 0 ];
    while (@stack) {
        my ( $node, $depth ) = ( pop @stack )->@*;
        my $rule = $node->rule;
        $text .= "$depth $rule " . $node->position . "\n" if defined $rule;
        push @stack, map { [ $_, defined $rule ? $depth + 1 : $depth ] } reverse $node->children->@*;
    }
    return $text;
}

my $perl  = build_perl_ir_parser( $grammar, start => 'Program' );
my %tree;
my @files = map { "lib/Chalk/$_" } qw(Grammar/Rule.pm Grammar/TypedPerl.pm Grammar/Perl/KeywordTable.pm
    MOP/Type.pm IR/Analysis/Ranges.pm Bootstrap/Context.pm Bootstrap/Semiring/Structural.pm);
local $ENV{CHALK_COUNT_FILTER_TIES} = 1;
my sub read_by ($parser, $file) {
    my $source = do { open my $fh, '<:utf8', $file or die "$file: $!"; local $/; <$fh> };
    $parser->semiring->flush_tie_log;
    $parser->semiring->reset_cache;
    my $r = $parser->parse_value($source);
    ok( $r && !$r->is_zero, "$file parses" );
    is( scalar $parser->semiring->tie_log->@*, 0, 'with one reading' );
    return tree($r);
}
$tree{$_} = read_by( $perl, $_ ) for @files;

# (the actions' factory is the last parser's made, so all of Perl's reading is before this)
my $both = build_typed_perl_parser();
ok( read_by( $both, $_ ) eq $tree{$_}, "$_: the same tree" ) for @files;

# A string as substr's fourth argument (the third's number was asked of it too).
{
    my $r = $perl->parse_value('my $s = "abc"; substr($s, 0, 1, "x");');
    ok( $r && !$r->is_zero, 'substr with a replacement parses' );
}

done_testing();
