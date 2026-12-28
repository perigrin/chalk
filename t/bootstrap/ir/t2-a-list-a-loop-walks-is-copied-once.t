# ABOUTME: A map, grep or foreach makes the list it walks once, before the loop (T2): made in the loop's test, it was
# ABOUTME: made again each pass, N items N times over. The items, and what the body stores, are perl's.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();
use Chalk::CodeGen::Pipeline ();

for my $case (
    [ 'a map over an array of a range', 'my @r = 1 .. 9; my @l = map { $_ + 1 } @r; print "@l\n";' ],
    [ 'a map over a list written out', 'my @l = map { $_ * 2 } 3, 4, 5; print "@l\n";' ],
    [ 'a grep, and a map of it', 'my @r = ( 5, 6, 7, 8 ); my @l = map { "<$_>" } grep { $_ % 2 } @r; print "@l\n";' ],
    [ 'a body that adds to the array', 'my @r = ( 1, 2 ); my @l = map { push @r, 9 if @r < 4; $_ + 1 } @r; print "@l @r\n";' ],
    [ 'a list a loop round it changes', 'my @r = ( 1, 2 ); for my $k ( 1 .. 3 ) { my @l = map { $_ + $k } @r; push @r, $k; print "@l\n" }' ],
    [ 'a body that changes its item', 'my @r = ( 1, 2, 3 ); my @l = map { $_ .= "x"; $_ } @r; print "@l @r\n";' ],
    [ 'through a reference', 'sub f ($r) { return [ map { $_ + 1 } $r->@* ] } print f( [ 4, 5 ] )->@*, "\n";' ],
    [ 'a grep of a hash\'s keys', 'my $m = { a => 1, bb => 2, c => 3 }; print scalar( grep { /b/ } keys $m->%* ), "\n";' ],
    [ 'a foreach over a hash\'s values', 'my %h = ( a => 1, b => 2 ); my $n = 0; for my $v ( values %h ) { $n += $v } print "$n\n";' ],
    [ 'a map over sorted keys', 'my %h = ( b => 1, a => 2, c => 3 ); print map( { "$_=$h{$_} " } sort keys %h ), "\n";' ],
    [ 'a foreach over a list reversed', 'my @r = ( 1, 2, 3 ); for my $e ( reverse @r ) { print $e } print "\n";' ],
    [ 'a body that deletes the keys walked', 'my %h = ( a => 1, b => 2, c => 3 ); for my $k ( sort keys %h ) { delete $h{$k}; print $k, scalar( keys %h ) } print "\n";' ],
    [ 'a foreach over two arrays', 'my @x = ( 4, 5 ); my @y = ( 6, 7 ); my $t = 0; for my $n ( @x, @y ) { $t += $n } print "$t\n";' ],
    [ 'a foreach over two arrays, its body adding to one', 'my @x = ( 4, 5 ); my @y = ( 6, 7 ); my $t = ""; for my $n ( @x, @y ) { push @x, 1 if @x < 5; $t .= $n } print "$t @x\n";' ],
    [ 'a foreach over two arrays, its body changing one', 'my @x = ( 4, 5 ); my @y = ( 6, 7 ); my $t = ""; for my $n ( @x, @y ) { $x[1] = 9; $y[1]++; $t .= $n } print "$t @x @y\n";' ],
    [ 'a foreach over a map and an array, each item handed to a sub', 'my %h = ( a => [ 1, 2 ], b => [3] ); my @y = ( 6, 7 ); my $t = 0; sub p ($v) { $t += $v } sub g ($r) { return $r->@* } for my $n ( ( map { g($_) } values %h ), @y ) { p($n) } print "$t\n";' ],
    [ 'a map over a list and a grep', 'my @x = ( 4, 5 ); my @y = ( 6, 7 ); my %z = map { $_ => 1 } @y, grep { $_ > 4 } @x; print join( ",", sort keys %z ), "\n";' ],
    [ 'a foreach over a choice of lists and an array', 'my @x = ( 4, 5 ); my @y = ( 6, 7 ); my $c = @x > 1; my $t = ""; for my $n ( ( $c ? @x : @y ), @y ) { $t .= $n } print "$t\n";' ],
    [ 'a sort by a block', 'my @r = ( 3, 1, 2 ); my @l = map { $_ * 2 } sort { $b <=> $a } @r; print "@l\n";' ],
) {
    my ( $name, $src ) = @$case;
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "use v5.42;\n$src"; close $fh;

    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    is $r->{verdict}, 'SAME', $name or diag $r->{why} // explain $r;
    my $wire = qx($^X -I$SON -MO=-q,SoN,sereal $pl 2>/dev/null);
    my ($u) = Chalk::CodeGen::Pipeline->new->run_detail( $wire, sub ( $g, $m ) { [ "main::__PROGRAM__", $g->{"main::__PROGRAM__"}->returns->[0] ] }, program_mode => 1 );
    my @test = $u->[0]{ll} =~ /^loop\d+:\n(.*?)^  br /gms;
    my @body = $u->[0]{ll} =~ /^body\d+:\n(.*?)^  br /gms;
    ok @test && !( grep { /t2_(?:new_array|aappend|hkeys|hvalues|arev|asort)\b/ } @test ) && !( grep { /t2_(?:new_args|aappend_alias)\b/ } @body ), "$name: no list made in a pass";
}

# A list a loop's test only asks for is made each pass: it may be another by then.
for my $case (
    [ 'the keys left', 'my %h = ( a => 1, b => 2, c => 3 ); while ( keys %h ) { my ($k) = sort keys %h; delete $h{$k}; print $k } print "\n";' ],
    [ 'the least of an array the body stores', 'my @w = ( 3, 2, 1 ); while ( ( sort { $a <=> $b } @w )[0] < 5 ) { $_++ for @w } print "@w\n";' ],
) {
    my ( $name, $src ) = @$case;
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "use v5.42;\n$src"; close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    is $r->{verdict}, 'SAME', "in a while's test: $name" or diag $r->{why} // explain $r;
}

done_testing;
