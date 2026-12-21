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
    # (`// return`: $ns is defined past it, so no new array is made -- the _may_reach shape)
    [ q{sub walk { my ($m) = @_; my $ns = $m->{nodes} // return 9; my $c = 0; for my $n (ref $ns eq "HASH" ? values $ns->%* : $ns->@*) { $c++ } return $c } print walk({ nodes => { a => 1, b => 2 } }), walk({ nodes => [1] }), walk({}), "\n";}, 'defined past `// return`, in an arm of a ?:' ],
    # (its element read again past a call: the list taken once, not made again of the state there)
    [ q{sub f { my ($n, $k) = @_; $n->{$k} } sub walk { my ($m) = @_; my $ns = $m->{nodes} // return 9; for my $n (ref $ns eq "HASH" ? values $ns->%* : $ns->@*) { return 1 if (f($n, "op") // "") eq "Call"; next unless $n->{op} eq "x"; } return 0 } print walk({ nodes => { a => {op=>"Call"}, b => {op=>"x"} } }), walk({ nodes => [{op=>"y"}] }), walk({}), "\n";}, 'its element read again past a call' ],
);
# (a string there: perl dies under strict refs; chalk stops, by name)
my @stops = (
    [ q{use strict; sub walk { my ($m) = @_; my $ns = $m->{nodes} // return 9; my $c = 0; for my $n (ref $ns eq "HASH" ? values $ns->%* : $ns->@*) { $c++ } return $c } print walk({ nodes => 7 }), "\n";}, 'a string there' ],
);

for my $case (@same) {
    my ( $src, $name ) = @$case;
    my $r = tap("$src\n");
    is $r->{verdict}, 'SAME', $name or diag $r->{why} // explain $r;
}

for my $case (@stops) {
    my ( $src, $name ) = @$case;
    my $r = tap("$src\n");
    ok $r->{verdict} eq 'REFUSED' || $r->{perl}{exit} && $r->{llvm}{exit} && ( $r->{llvm}{err} // '' ) =~ /refused at run time/, "$name: a loud stop where perl dies" or diag explain $r;
}

done_testing;
