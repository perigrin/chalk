# ABOUTME: A ?: a foreach, map or grep aliases yields the places of the arm taken (a place-select):
# ABOUTME: its element is created, its deref vivified, a store through the alias lands, as under perl.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

# FOUND SELF-HOSTING (lib/Chalk/IR/Serialize/WireReads.pm:
# `... for grep { defined } ref $in->[$i] ? $in->[$i]->@* : $in->[$i]`).

sub tap ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $src; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

my @same = (
    [ q{use v5.36; my %cons; my $in = [ 2, [3, undef] ]; for my $i (0 .. $#$in) { push $cons{$_}->@*, $i for grep { defined } ref $in->[$i] ? $in->[$i]->@* : $in->[$i] } say join(",", map { "$_=@{$cons{$_}}" } sort keys %cons);}, 'the WireReads shape: a grep over a ?: of a deref and an element' ],
    [ q{use v5.36; my @a = (1, 2); my $c = @ARGV ? 0 : 1; for my $x ($c ? @a : $a[0]) { $x .= "!" } say "@a";}, 'a store through the alias lands in the arm taken' ],
    [ q{use v5.36; my @a = (1, 2); my $c = @ARGV ? 1 : 0; for my $x ($c ? @a : $a[0]) { $x .= "!" } say "@a";}, 'the other arm: its element' ],
    [ q{use v5.36; my @c; my $k = 1; my @s = grep { 1 } $k ? $c[4] : (); say scalar(@c), " ", scalar(@s);}, 'a grep makes the element of the arm taken' ],
    [ q{use v5.36; my $r = [undef]; my $k = 1; my @t = grep { 1 } $k ? $r->[0]->@* : (); say ref $r->[0];}, 'a grep vivifies the deref of the arm taken' ],
    [ q{use v5.36; my $r = [undef]; my $k = 0; my @t = grep { 1 } $k ? $r->[0]->@* : (); say defined $r->[0] ? "d" : "u";}, 'the arm not taken vivifies nothing' ],
    [ q{use v5.36; my @a = (1, 2); my $k = 0; my $j = 0; $_ .= "!" for ( $k ? (9) : $j ? () : @a ); say "@a";}, 'a store through the alias of a nested ?:\'s array arm' ],
);
# (a body that also reshapes the array: perl's list is the one made at entry -- refused by name, or right)
my @never_wrong = (

    # (FOUND SELF-HOSTING, WireReads.pm: `grep { defined && !ref } ( C ? $targets->($_) : D ? @$in : () )`)
    [ q{use v5.36; my $targets = sub ($n) { ($n->{a}, $n->{b}) }; my %by = (1 => 1, 2 => 2); my @nodes = ({ op => "Assign", a => 1, b => 2 }, { op => "Call", inputs => [2, [3]] }, { op => "X" }); my $c = grep { my ($op, $in) = ($_->{op}, $_->{inputs} // []); grep { $by{$_} } grep { defined && !ref } ( $op eq "Assign" ? $targets->($_) : $op eq "Call" ? @$in : () ) } @nodes; say $c;}, 'a grep over a ?: nested in a ?:, its arms lists' ],
    [ q{use v5.36; my @a = (1, 2); my $x = 5; my $k = 1; $_ .= "!" for ( $k ? ($x, @a) : () ); say "$x @a";}, 'a store through a list arm\'s items: each its place' ],
    [ q{use v5.36; sub targets ($n) { ($n->{a}, $n->{b}) } my %by = (1 => 1); my @nodes = ({ op => 'Assign', a => 1, b => 2 }, { op => 'Call', inputs => [2, [3]] }); my $c = grep { my ( $op, $in ) = ( $_->{op}, $_->{inputs} // [] ); grep { $_ = 0 } grep { defined && !ref } ( $op eq 'Assign' ? targets($_) : $op eq 'Call' ? @$in : () ) } @nodes; say "$c $nodes[1]{inputs}[0]";}, 'a grep block storing what a ?: of a call and an array hands on' ],
    [ q{use v5.36; my $r = [1, 2]; my $k = 1; my @a = (0); for my $x ($k ? $r->@* : $a[0]) { push $r->@*, 9 if @$r < 4; $x .= "!" } say "@$r";}, 'a body pushing onto the array' ],
    [ q{use v5.36; my $r = [1, 2]; my $k = 0; my @a = (0); for my $x ($k ? $r->@* : $a[0]) { push @a, 9; $x .= "!" } say "@a";}, 'a body pushing onto the element arm\'s array' ],
);

for my $case (@same) {
    my ( $src, $name ) = @$case;
    my $r = tap("$src\n");
    is $r->{verdict}, 'SAME', $name or diag $r->{why} // explain $r;
}
for my $case (@never_wrong) {
    my ( $src, $name ) = @$case;
    my $r = tap("$src\n");
    isnt $r->{verdict}, 'DIFFERS', "$name: never a silent wrong answer" or diag $r->{why} // explain $r;
}

done_testing;
