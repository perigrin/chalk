# ABOUTME: A foreach over `$ns->@*`, $ns a `my` copy of an element, walks its array;
# ABOUTME: undef there, perl makes $ns a new array first (OPpDEREF_AV under OPf_MOD).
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
# WireCheck::_may_reach's `my $ns = $m->{nodes} // return 1`, then a foreach over it).

sub tap ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $src; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

my @same = (
    [ q{sub walk { my ($m) = @_; my $ns = $m->{nodes}; my $c = ""; for my $n ($ns->@*) { $c .= $n } return $c } print walk({ nodes => ["a", "b"] }), "\n";}, 'an array there: its elements' ],
    [ q{sub walk { my ($m) = @_; my $ns = $m->{nodes}; my $c = 0; for my $n ($ns->@*) { $c++ } return $c . ref($ns) . exists $m->{nodes} } print walk({}), "\n";}, 'undef there: $ns a new array, the element untouched' ],
);
# (in an arm of a ?: -- the _may_reach shape -- no Proj to make the new one on: refused for now)
my @not_wrong = (
    [ q{sub walk { my ($m) = @_; my $ns = $m->{nodes} // return 9; my $c = 0; for my $n (ref $ns eq "HASH" ? values $ns->%* : $ns->@*) { $c++ } return $c } print walk({ nodes => { a => 1, b => 2 } }), walk({ nodes => [1] }), walk({}), "\n";}, 'the _may_reach shape' ],
);

for my $case (@same) {
    my ( $src, $name ) = @$case;
    my $r = tap("$src\n");
    is $r->{verdict}, 'SAME', $name or diag $r->{why} // explain $r;
}

for my $case (@not_wrong) {
    my ( $src, $name ) = @$case;
    my $r = tap("$src\n");
    like $r->{verdict}, qr/\A(?:SAME|REFUSED)\z/, $name or diag $r->{why} // explain $r;
}

done_testing;
