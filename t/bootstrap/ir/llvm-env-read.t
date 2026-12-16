# ABOUTME: G7 host interface -- $ENV{KEY} (B::SoN's EnvRead) reads the environment through %ENV's
# ABOUTME: metaobject (Chalk::Impl::ENV, getenv by the C functor), libperl-free; each case as perl 5.44.
use 5.42.0;
use utf8;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
require Chalk::CodeGen::Harness::TapDiff;

sub tap ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "$src\n"; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

# (the lli and perl children inherit this test's environment)
local $ENV{CHALK_G7_TEST} = 'hostval';
delete local $ENV{CHALK_G7_UNSET};

my %case = (
    'a set key is its value'                        => q{print "[$ENV{CHALK_G7_TEST}]\n";},
    'an unset key prints as the empty string'       => q{no warnings; print "[$ENV{CHALK_G7_UNSET}]\n";},
    'an unset key takes the // default'             => q{print "[", $ENV{CHALK_G7_UNSET} // 'dflt', "]\n";},
    'a set key is defined to //'                    => q{print "[", $ENV{CHALK_G7_TEST} // 'dflt', "]\n";},
    'defined is false for an unset key'             => q{print "[", defined $ENV{CHALK_G7_UNSET} ? 1 : '', "]\n";},
    'length of the value'                           => q{print "[", length $ENV{CHALK_G7_TEST}, "]\n";},
    'a chained // over an unset key takes the last' => q{print "[", $ENV{CHALK_G7_UNSET} // $ENV{CHALK_G7_UNSET} // 'z', "]\n";},
    'defined over a ternary choosing an unset key'  => q{my $c = 1; print "[", defined( $c ? $ENV{CHALK_G7_UNSET} : 'z' ) ? 1 : '', "]\n";},
    'two method bodies each read the environment'   => q{package E; sub new { bless {}, shift } sub a { $ENV{CHALK_G7_TEST} } sub b { $ENV{CHALK_G7_TEST} } package main; my $o = E->new; print "[", $o->a, $o->b, "]\n";},
);
for my $name ( sort keys %case ) {
    my $r = tap( $case{$name} );
    is $r->{verdict}, 'SAME', $name or diag $r->{why} // explain $r;
}

done_testing;
