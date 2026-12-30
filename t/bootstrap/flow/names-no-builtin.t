# ABOUTME: Chalk::IR::Analysis::Flow names no operator and no builtin: what each takes and gives is data, of
# ABOUTME: CORE.tpm (CoreTable) and of TypeLibrary::gives, and a node says which it is.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Grammar::Perl::BuiltinTable;
use Chalk::Grammar::Perl::CoreTable;

# named($source) -> the names of operators and builtins among its strings.
my sub named ($source) {
    $source =~ s/^\s*#.*$//mg;
    my %known = map { ( $_ => 1 ) } Chalk::Grammar::Perl::BuiltinTable::names(), map { map { $_->{name} } @$_ } Chalk::Grammar::Perl::CoreTable::levels()->@*;
    my @string = $source =~ /(?<![\w\$])(?:'([^'\n]*)'|"([^"\n]*)")/g;
    return grep { defined && $known{$_} } @string, map { split ' ' } $source =~ /\bqw\(([^)]*)\)/g;
}

open my $in, '<:utf8', 'lib/Chalk/IR/Analysis/Flow.pm' or die "Flow.pm: $!\n";
my $source = do { local $/; <$in> };
# ('|' joins and splits the names of types, and '%' and '&' are sigils)
is( join( ' ', grep { !/^[|%&]$/ } named($source) ), '', 'it names none' );
is( join( ' ', named(q{return $INT if $name eq 'push' || $op eq "+"; for (qw(shift pop)) { }}) ), 'push + shift pop', 'the test sees one' );

done_testing;
