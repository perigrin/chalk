# ABOUTME: `delete @h{LIST}` in void context whose keys are a list known only at run time
# ABOUTME: (an array, a grep) removes each key, as perl does: one Delete over the list.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

# FOUND SELF-HOSTING (Chalk::IR::Serialize::JSON::from_json:
# `delete $data->{methods}->@{@gone}` and `delete @$h{@out}`).

sub tap ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $src; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

my @same = (
    [ q{use v5.36; my %h = (a => 1, b => 2, c => 3); my @k = grep { $_ ne "b" } sort keys %h; delete @h{@k}; say join ",", map { "$_=$h{$_}" } sort keys %h;}, 'an array of keys' ],
    [ q{use v5.36; my $d = { m => { a => 1, b => 2, c => 3 } }; my @gone = grep { $_ ne "b" } keys $d->{m}->%*; delete $d->{m}->@{@gone}; say join ",", sort keys $d->{m}->%*;}, 'through a reference, the shape of from_json' ],
    [ q{use v5.36; my %h = (a => 1); my @k; delete @h{@k}; say scalar keys %h;}, 'no keys' ],
    [ q{use v5.36; my %h = (a => 1, b => 2); my @k = grep { 1 } qw(a a z); delete @h{@k}; say join ",", sort keys %h;}, 'a key twice, and one not there' ],
);

for my $case (@same) {
    my ( $src, $name ) = @$case;
    my $r = tap("$src\n");
    is $r->{verdict}, 'SAME', $name or diag $r->{why} // explain $r;
}

done_testing;
