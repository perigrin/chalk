# ABOUTME: A store through the topic into what a sub returned (`grep { $_->[1] } nodes()`)
# ABOUTME: needs no site: leavesub copies, so the store never dies on a read-only value.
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
# WireCheck::check's `grep { $self->_is_bless( $_->[1] ) } $self->_all_nodes`, in a program with an eval).

sub tap ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $src; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

my @same = (
    [ q{sub nodes { return (undef, [0, 1]) } eval { 1 }; my @l = grep { $_->[1] } nodes(); print scalar(@l), "\n";}, 'a grep over a sub\'s results, undef among them' ],
    [ q{sub nodes { return ([1, 2], [3, 4]) } eval { 1 }; print join(",", map { $_->[1] } nodes()), "\n";}, 'a map over a sub\'s results' ],
    # (grep keeps the cell its block made an array: the store and the kept place are one)
    [ q{sub nodes { return (undef, [1]) } eval { 1 }; my @l = grep { $_->[0]; 1 } nodes(); print scalar(@l), ref $l[0], "\n";}, 'a grep keeping a sub\'s result its block made an array' ],
    # (a method's results, read through in an argument: no @_ store refused)
    [ q{package W; sub new { bless {}, shift } sub nodes { return (undef, [0, [1]], [0, 2]) } sub isb { ref $_[1] ? 1 : 0 } package main; eval { 1 }; my $s = W->new; my @l = grep { $s->isb($_->[1]) } $s->nodes; print scalar(@l), ref $l[0], "\n";}, 'a grep over a method\'s results, its block passing an element read through' ],
);
# (a literal's undef is read-only: perl dies, and chalk must not answer otherwise)
my @not_wrong = (
    [ q{eval { 1 }; my @l = grep { $_->[0] } (undef, 1); print scalar(@l), "\n";}, 'a grep over a literal list' ],
);

for my $case (@same) {
    my ( $src, $name ) = @$case;
    my $r = tap("$src\n");
    is $r->{verdict}, 'SAME', $name or diag $r->{why} // explain $r;
}
for my $case (@not_wrong) {
    my ( $src, $name ) = @$case;
    my $r = tap("$src\n");
    ok $r->{verdict} =~ /\A(?:SAME|REFUSED)\z/ || $r->{perl}{exit} && $r->{llvm}{exit} && ( $r->{llvm}{err} // '' ) =~ /refused at run time/, "$name: never another answer" or diag explain $r;
}

done_testing;
