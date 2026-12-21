# ABOUTME: A foreach alias derefed whole as a map, grep or foreach list (`map { } @$i`) makes
# ABOUTME: the element an array first when it is undef, as perl does (OPpDEREF_AV under OPf_MOD).
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

# FOUND SELF-HOSTING (lexical-access-identity.t: Chalk::IR::Node::_serialize_inputs,
# `map { ... } $input->@*` in an elsif arm of a foreach over the inputs).

sub tap ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $src; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

my @same = (
    [ q{use v5.36; my @l = (undef, [1]); my @p; for my $i (@l) { my @d = map { $_ } @$i; push @p, scalar @d } say "@p [", join(",", map { ref } @l), "]";}, 'a map over an alias, undef there' ],
    [ q{use v5.36; my @l = (undef, [1]); my @p; for my $i (@l) { if (@p > 5) { push @p, "u" } else { my @d = map { $_ } @$i; push @p, scalar @d } } say "@p [", join(",", map { ref } @l), "]";}, 'in an arm, past a push in the other' ],
    [ q{use v5.36; sub ser ($l) { my @p; for my $i ($l->@*) { if (!defined $i) { push @p, "u" } elsif (ref $i eq "ARRAY") { my @d = map { $_ } $i->@*; push @p, "@d" } else { push @p, $i->{id} } } return @p } say join "|", ser([[1, 2], undef, {id => 3}]);}, 'the shape of _serialize_inputs' ],
    [ q{use v5.36; my @l = (undef); my $n = 0; for my $i (@l) { $n += grep { 1 } $i->@* } say "$n ", ref $l[0];}, 'a grep over an alias' ],
);

for my $case (@same) {
    my ( $src, $name ) = @$case;
    my $r = tap("$src\n");
    is $r->{verdict}, 'SAME', $name or diag $r->{why} // explain $r;
}

done_testing;
