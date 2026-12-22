# ABOUTME: A die out of a foreach/grep aliasing $_ (where the program reads $_), caught by an eval
# ABOUTME: outside the loop: $_ is what it was before the loop, as perl's savestack puts it back.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

# FOUND SELF-HOSTING (t/bootstrap/ir/wire-reads-frees-what-it-checks.t: an
# eval round WireReads::check, whose greps call subs reading $_).

my sub tap ($prog) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $prog; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

my $show = q{use v5.36; sub show { print defined $_ ? "[$_]" : "[u]" } };
my @same = (
    [ q{sub inner { for (qw(a b)) { show(); die "y\n" if $_ eq "b" } } eval { inner() }; show(); print "\n";}, q{a die in a sub's loop, up to the caller's eval} ],
    [ q{sub boom { die "z\n" } sub inner { for (qw(a b)) { show(); boom() if $_ eq "b" } } eval { inner() }; show(); print "\n";}, q{a die in a sub the loop calls} ],
    [ q{sub inner { my @k = grep { show(); die "g\n" if $_ eq "b"; 1 } qw(a b c); scalar @k } eval { inner() }; show(); print "\n";}, q{a die out of a grep} ],
    [ q{sub mid { for (qw(x)) { show(); inner() } } sub inner { for (qw(a b)) { show(); die "y\n" if $_ eq "b" } } eval { mid() }; show(); print "\n";}, q{two subs' loops: each puts its own back} ],
    [ q{for (1, 2) { eval { die "q\n" }; show() } show(); print "\n";}, q{an eval inside the loop: the loop goes on} ],
);
for my $case (@same) {
    my ( $prog, $name ) = @$case;
    my $r = tap( $show . $prog );
    is $r->{verdict}, 'SAME', $name or diag $r->{why} // explain $r;
}

done_testing;
