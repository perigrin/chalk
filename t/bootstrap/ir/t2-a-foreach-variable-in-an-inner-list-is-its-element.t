# ABOUTME: A foreach's variable passed to a call beside a reference, then an item of an inner foreach's, map's or grep's
# ABOUTME: list, is the element it aliases, read and stored (it read as undef: found compiling T2 with itself).
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

for my $case (
    [ 'a foreach item',             't', '$o .= "$_;" for $c, 9;' ],
    [ 'stored by the inner body',   't', 'my @m = (8); $_ .= "z" for $c, @m; $o .= "$c@m;";' ],
    [ 'a map item',                 'u', '$o .= join ",", map { "<$_>" } $c, 9;' ],
    [ 'a map item stored',          'u', '$o .= join ",", map { $_ .= "m"; $_ } $c, my $t = 9;' ],
    [ 'a grep item stored',         't', '$o .= scalar grep { $_ .= "g" } $c, my $t = 3;' ],
    [ 'after the array is shifted', 't', 'shift @at if $c eq "1"; $o .= "$_;" for $c, 9;' ],
    [ 'the only item',              't', 'for ($c) { $_ .= "q"; $o .= $_ }' ],
    [ 'in an arm of a choice',      't', '$o .= "$_;" for $h{x} ? $c : 4, $c ? $c : 3;' ],
) {
    my ( $name, $call, $body ) = @$case;
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "use v5.42; sub t { return 0 } sub u { \$_[0] .= 'u'; return 0 } sub f (\@at) { my \$o = ''; my %h; "
        . "for my \$c (\@at) { $call( \$c, \\%h ); $body } return \"\$o \@at\" } print f( 1, 5, 6 ), \"\\n\";\n";
    close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    is $r->{verdict}, 'SAME', $name or diag $r->{why} // explain $r;
}

done_testing;
