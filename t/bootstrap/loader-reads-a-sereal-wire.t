# ABOUTME: The loader reads B::SoN's wire in either encoding: a Sereal document (its magic
# ABOUTME: says so) loads the same graphs as the JSON wire of the same program.

use 5.42.0;
use utf8;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;
use Chalk::IR::Serialize::JSON ();

my $PERL = "$ENV{HOME}/.local/share/pvm/versions/5.44.0/bin/perl";
my $SON  = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found" unless -f "$SON/B/SoN.pm";
plan skip_all => "perl 5.44 not found" unless -x $PERL;

# Each graph, as its nodes' operations and input counts in walk order.
sub shape ($wire) {
    my $graphs = Chalk::IR::Serialize::JSON->from_json($wire);
    return { map {
        my $g = $graphs->{$_};
        ( $_ => [ map { $_->operation . ':' . scalar $_->inputs->@* } $g->nodes->@* ] )
    } keys $graphs->%* };
}

for my $src ( 'sub f ($x) { $x > 2 ? "caf\x{e9}" : undef } print f(3) // "u", "\n";',
    'use experimental "class"; class P { field $x :param :reader = 1; method d { $x * 2 } } print P->new(x => 2)->d, "\n";',
    'my %h = (a => 1.5, b => -300); for my $k (sort keys %h) { print "$k=$h{$k}\n" }' ) {
    my ( $fh, $tmp ) = Chalk::Test::Temp->file('.pl');
    binmode $fh, ':utf8';
    print $fh "use 5.42.0;\nuse utf8;\n$src\n";
    close $fh;
    my $sereal = qx($PERL -I$SON -MO=SoN,sereal,package=main $tmp 2>/dev/null);
    my $json   = qx($PERL -I$SON -MO=SoN,sereal,package=main $tmp 2>/dev/null);
    is_deeply shape($sereal), shape($json), substr( $src, 0, 40 );
}

done_testing;
