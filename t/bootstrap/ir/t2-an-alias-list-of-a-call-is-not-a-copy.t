# ABOUTME: B::SoN's AliasList of what sort, reverse or values hands on is those scalars: T2 walks
# ABOUTME: them, not copies, and refuses by name a sorted array handed to a sub that writes it.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::TapDiff ();

for my $loop ( 'sort { $a <=> $b } $h->@*', 'reverse 0, $h->@*' ) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "use v5.36; sub f (\$h, \$k) { my \$o = ''; for my \$c ($loop) { \$k->(\$h); \$o .= \"\$c,\" } \$o }\n"
        . 'print f( [ 5, 6 ], sub ($h) { $_ += 10 for $h->@* } ), "\n";' . "\n";
    close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    is $r->{verdict}, 'SAME', "not walked as a copy: $loop" or diag $r->{why};
}

# (B::SoN reads @a after such a call as it was before it)
for my $list ( 'sort { $a <=> $b } @a', 'reverse @a', 'sort { my $x = $a <=> $b; $x } @a' ) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh 'use v5.42; sub w { $_[0] .= "w" } my @a = (3, 1, 2); ' . "w($list); print \"\@a\\n\";\n";
    close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    is $r->{verdict}, 'REFUSED', "a sub that writes its arguments given $list";
    like $r->{why}, qr/a list perl may alias \(Call\)/, '... by name';
}

# (keys makes new scalars: a list of them sorted or reversed is theirs alone,
# and a copy is no other -- corpus/curly's dijkstra)
for my $list ( 'sort keys %g', 'sort { $b cmp $a } keys %g', 'reverse sort keys %g' ) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "use v5.42; my %g = (b => 2, a => 1); sub f (\$g, \$s) { my %d = %\$g; return ( \\%d, 1 ) }\n"
        . "for my \$s ($list) { my (\$d) = f( \\%g, \$s ); print \"\$s\$d->{a}\\n\" } print join(',', sort keys %g), \"\\n\";\n";
    close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    is $r->{verdict}, 'SAME', "walked: $list" or diag $r->{why};
}

done_testing;
