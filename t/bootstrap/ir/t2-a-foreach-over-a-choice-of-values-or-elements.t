# ABOUTME: A foreach over `ref $r eq 'HASH' ? values $r->%* : $r->@*` walks the
# ABOUTME: hash's own value scalars or the array's elements: a store through it is theirs.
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
# WireCheck::_may_reach's `for my $n ( ref $ns eq 'HASH' ? values $ns->%* : $ns->@* )`).

sub tap ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $src; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

my @same = (
    [ q{sub f { $_[0] > 2 } my %h = (a => 1, b => 3); my @a = (4, 1); my $n = 0; for my $r (\%h, \@a) { for my $x (ref $r eq 'HASH' ? values $r->%* : $r->@*) { $n++ if f($x) } } print "$n\n";}, 'a sub reads it' ],
    [ q{my %h = (a => 1, b => 2); my @a = (3, 4); for my $r (\%h, \@a) { for my $x (ref $r eq 'HASH' ? values $r->%* : $r->@*) { $x *= 10 } } print join(",", map { $h{$_} } sort keys %h), " @a\n";}, 'stored through: the hash\'s values, the array\'s elements' ],
    [ q{sub g { $_[0] .= "!" } my %h = (a => "x"); my @a = ("y"); for my $r (\@a, \%h) { for my $x (ref $r eq 'HASH' ? values $r->%* : $r->@*) { g($x) } } print "$h{a} @a\n";}, 'a sub stores through it' ],
    [ q{sub g { $_[0] .= "!" } sub walk { my ($ns) = @_; for my $x (ref $ns eq "HASH" ? values $ns->%* : $ns->@*) { g($x) } } my %h = (a => "x", b => "z"); my @a = ("y"); walk(\%h); walk(\@a); print "$h{a} $h{b} @a\n";}, 'in a sub, of an aggregate B::SoN names no place for' ],
);

for my $case (@same) {
    my ( $src, $name ) = @$case;
    my $r = tap("$src\n");
    is $r->{verdict}, 'SAME', $name or diag $r->{why} // explain $r;
}

done_testing;
