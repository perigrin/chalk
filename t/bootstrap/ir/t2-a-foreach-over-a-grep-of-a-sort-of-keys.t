# ABOUTME: A foreach over grep { } sort keys %h walks the new scalars keys made:
# ABOUTME: a store through the loop variable (or a sub's $_[0]) is that scalar's.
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
# WireCheck::check's `for my $d ( grep { ... } sort keys $defined->%* )`).

sub tap ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $src; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

my @same = (
    [ q{sub f { $_[0] =~ /a/ } my %h = (b => 1, a => 2, c => 3); my $n = 0; for my $d (grep { /[ab]/ } sort keys %h) { next if f($d); $n++; print "$d\n" } print "n=$n\n";}, 'a sub reads the loop variable' ],
    [ q{my %h = (b => 1, a => 2); sub nodes { map { "$_!" } sort keys %h } sub f { $_[0] =~ /a/ } my $n = 0; for my $e (grep { length } nodes()) { next if f($e); $n++; print "$e\n" } print "n=$n\n";}, 'a grep over the results of a sub' ],
);

# (stores through $d meet other refusals today: never a wrong answer)
my @not_wrong = (
    [ q{sub f { $_[0] .= "!" } my %h = (b => 1, a => 2); for my $d (grep { /[ab]/ } sort keys %h) { f($d); print "$d\n" } print join(",", sort keys %h), "\n";}, 'a sub stores through it: the key is not the hash\'s' ],
    [ q{my %h = (b => 1, a => 2); for my $d (reverse sort keys %h) { $d .= "x"; print "$d\n" } print join(",", sort keys %h), "\n";}, 'reverse over sort over keys, stored' ],
    [ q{my %h = (b => 1, a => 2); sub nodes { map { "$_!" } sort keys %h } sub f { $_[0] .= "?" } for my $e (grep { length } nodes()) { f($e); print "$e\n" }}, 'a grep over the results of a sub, stored through' ],
);

for my $case (@same) {
    my ( $src, $name ) = @$case;
    my $r = tap("$src\n");
    is $r->{verdict}, 'SAME', $name or diag $r->{why} // explain $r;
}

for my $case (@not_wrong) {
    my ( $src, $name ) = @$case;
    my $r = tap("$src\n");
    ok $r->{verdict} eq q{SAME} || $r->{verdict} eq q{REFUSED}, "$name: $r->{verdict}" or diag $r->{why} // explain $r;
}

done_testing;
