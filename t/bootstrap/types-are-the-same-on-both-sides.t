# ABOUTME: B::SoN and Chalk have one set of type classes in two trees: SoN::MOP::Type's source, with
# ABOUTME: its prefix changed to Chalk's, is Chalk::MOP::Type's.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;

my $son = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "B::SoN is not at $son (set PERL5_SON_LIB)" unless -f "$son/B/SoN.pm";

my $source = sub ($file) {
    open my $in, '<:raw', $file or return "no $file";
    local $/;
    return scalar <$in>;
};
is( $source->("$son/SoN/MOP/Type.pm") =~ s/\bSoN::/Chalk::/gr, $source->('lib/Chalk/MOP/Type.pm'), 'the two files, but for the prefix' );

done_testing;
