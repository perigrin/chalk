# ABOUTME: Guards the constructor-argument field-type inference (019f0597).
# ABOUTME: A field with a :param has the type of what the constructors give it: text, a whole number, a fraction.

use 5.42.0;
use lib 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

use Chalk::IR::Loader;

my $PERL = "$ENV{HOME}/.local/share/pvm/versions/5.44.0/bin/perl";
my $SON  = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";

# Produce a JSON for a one-field class constructed with the given literal, load
# it, and return the field's inferred type (or undef).
sub field_type_for ($class, $field, $literal) {
    my $src = <<"PL";
use feature 'class';
no warnings 'experimental::class';
class $class { field \$$field :param; method get { \$$field } }
package main;
sub corpus_case { my \$o = $class->new($field => $literal); \$o->get }
corpus_case();
PL
    my ($fh, $tmp) = Chalk::Test::Temp->file('.pl');
    print $fh $src; close $fh;
    my $json = qx($PERL -I$SON -MO=SoN,sereal,package=main,package=$class $tmp 2>/dev/null);
    return undef unless $json =~ /\S/;
    my $graphs = Chalk::IR::Loader->load($json);
    # (what its accessor reads: the types are the graph's, no field keeps one of its own)
    my ($read) = grep { $_->operation eq 'FieldAccess' } $graphs->{"${class}::get"}->nodes->@*;
    return $read ? $read->stamp_name : undef;
}

subtest 'a Str :param field infers Str from the constructor arg' => sub {
    is(field_type_for('FStr', 'v', q{"hi"}), 'Str',
        'Str construction types the field Str');
};

subtest 'an Int :param field infers Int from the constructor arg' => sub {
    is(field_type_for('FInt', 'v', '42'), 'Int',
        'Int construction types the field Int');
};

subtest 'a field given a fraction is a Num, and one given 3.0 a whole number' => sub {
    is(field_type_for('FNum', 'v', '1.5'), 'Num', 'a fraction');
    is(field_type_for('FWhole', 'v', '3.0'), 'Int', 'Int is a whole number, however it is written');
};

done_testing();
