# ABOUTME: $_ read after a call that stores into the element it aliases: the element as it is now, whichever
# ABOUTME: list the foreach, map or grep walks -- an array, a hash's values, a slice, a sorted list, a mix.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

sub verdict ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "use v5.42; $src";
    close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

my $A = 'my @x = (1, 2); sub c { $x[0] = 9; "c" } ';
my $H = 'my %x = (k => 1); sub c { $x{k} = 9; "c" } ';
for my $src (
    $A . 'for (@x) { c(); print "$_\n" }',
    $A . 'print join(",", map { c(); $_ } @x), "\n";',
    $A . 'print join(",", map { c(); $_ } @x[0, 1]), "\n";',
    $H . 'for (values %x) { c(); print "$_\n" }',
    $H . 'print join(",", map { c(); $_ } values %x), "\n";',
    $H . 'print join(",", grep { c(); $_ > 5 } values %x), "\n";',
    $H . 'print join(",", map { c(); $_ } @x{"k", "k"}), "\n";',
    'our @x = (1, 2); sub c { $x[0] = 9; "c" } print join(",", map { c(); $_ } @x), "\n";',
    'my $x = { k => 1 }; sub c { $x->{k} = 9; "c" } print join(",", map { c(); $_ } values %$x), "\n";',
    'my $x = [1, 2]; sub c { $x->[0] = 9; "c" } print join(",", map { c(); $_ } @$x), "\n";',
    # (through @_, which holds the item, of whichever kind)
    'sub g { $_[0] .= "!" } my %h = (a => "ab"); for (values %h) { g($_); print "[$_]" } print "[$h{a}]\n";',
    'sub g { $_[0] .= "!" } my %h = (a => "ab", b => "cd"); my @o = map { g($_); $_ } @h{qw(a b)}; print "[@o][$h{a}$h{b}]\n";',
    # (through a reference to the element, or a loop over them)
    'my %x = (k => 1); my $r = \$x{k}; sub c { $$r = 9; "c" } print join(",", map { c(); $_ } values %x), "\n";',
    'my @x = (1, 2); my $r = \$x[0]; sub c { $$r = 9; "c" } print join(",", map { c(); $_ } @x), "\n";',
    'my %x = (k => 1); sub c { $_ = 9 for values %x; "c" } print join(",", map { c(); $_ } values %x), "\n";',
    'sub g { my $r = \$_[0]; $$r = 5 } my %h = (a => 1); for (values %h) { g($_); print "[$_]" } print "[$h{a}]\n";',
    # (a store of the other kind, or none, is not the item's)
    'my @x = (1, 2); my %h; sub c { $h{k} = 9; "c" } print join(",", map { c(); $_ } @x), "\n";',
    'my @x = (1, 2); sub c { "c" } print join(",", map { c(); $_ } @x), "\n";',
) {
    is( verdict($src)->{verdict}, 'SAME', "perl's answer: $src" );
}
for my $src (
    $A . 'print join(",", map { c(); $_ } sort @x), "\n";',
    $A . 'print join(",", map { c(); $_ } reverse @x), "\n";',
    $A . 'print join(",", map { c(); $_ } @x, 3), "\n";',
    $A . 'print join(",", map { c(); $_ } grep { $_ } @x), "\n";',
    $A . 'my $z = 1; print join(",", map { c(); $_ } $z ? @x : ()), "\n";',
) {
    like( verdict($src)->{verdict}, qr/\A(?:SAME|REFUSED)\z/, "perl's answer, or refused by name: $src" );
}

done_testing;
