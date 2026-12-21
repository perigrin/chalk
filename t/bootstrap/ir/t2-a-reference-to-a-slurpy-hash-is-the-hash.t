# ABOUTME: `\%h` of a signature's slurpy hash (`sub check (%methods) { ... \%methods }`)
# ABOUTME: is a reference to that hash, one hash through both names, as perl's.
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
# its `sub check (%methods) { ... methods => \%methods ... }`).

sub tap ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $src; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

my @same = (
    [ q{use v5.36; sub f (%h) { my $r = \%h; $r->{a} = 2; return join ",", $h{a}, ref $r, scalar keys %h } say f(a => 1, b => 3);}, 'a store through the reference is the hash\'s' ],
    [ q{use v5.36; sub g ($r) { return join ",", map { "$_=$r->{$_}" } sort keys $r->%* } sub f (%h) { return g(\%h) } say f(x => 1, y => 2);}, 'the reference passed to a sub' ],
);

for my $case (@same) {
    my ( $src, $name ) = @$case;
    my $r = tap("$src\n");
    is $r->{verdict}, 'SAME', $name or diag $r->{why} // explain $r;
}

done_testing;
