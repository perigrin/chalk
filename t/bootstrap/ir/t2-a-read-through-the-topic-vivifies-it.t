# ABOUTME: A read through the topic aliased to an element (`$_->[0]{op}` in a grep, map, foreach)
# ABOUTME: makes the element an array first when it is undef there, as perl does.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();


# FOUND SELF-HOSTING (wire-check-a-value-in-its-callers-context-is-a-subs-value.t:
# WireCheck::_inert's `grep { $_->[0]{op} ne 'Return' } ...`).

sub tap ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $src; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

my @same = (
    [ q{sub inert { my ($g, $id) = @_; return 0 if grep { $_->[0]{op} ne 'Return' } ( $g->{cons}{$id} // [] )->@*; return 1 } print inert({ cons => { 1 => [[{op=>'Return'}]] } }, 1), inert({ cons => { 1 => [[{op=>'x'}]] } }, 1), inert({}, 2), "\n";}, 'a grep, an array there' ],
    [ q{my @l = (undef); my $n = grep { $_->[0]{op} } @l; print $n, ref $l[0], ref $l[0][0], "\n";}, 'a grep, undef there: made an array, then a hash' ],
    [ q{my @l = ([[1, 2]]); my @m = map { $_->[0][1] } @l; print "@m\n";}, 'a map' ],
    [ q{my %h = (a => undef); for (values %h) { my $x = $_->{k} } print ref $h{a}, "\n";}, 'a foreach over a hash\'s values, undef there' ],
);

for my $case (@same) {
    my ( $src, $name ) = @$case;
    my $r = tap("$src\n");
    is $r->{verdict}, 'SAME', $name or diag $r->{why} // explain $r;
}

done_testing;
