# ABOUTME: main is a package like any other: the loader builds main's Class from its record on the
# ABOUTME: wire, its symbols (imports and all) among it. Needs B::SoN's main package record.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Pipeline ();

# (a module written for this: perl's own are not chalk's to compile)
my $dir = Chalk::Test::Temp->dir;
{ open my $m, '>', "$dir/UrFloor.pm" or die $!; print $m "package UrFloor;\nsub floor { int \$_[0] }\n1;\n"; close $m }

sub mop_of ($src) {
    my ($fh, $pl) = Chalk::Test::Temp->file('.pl');
    print $fh $src; close $fh;
    my $json = qx($^X -I$SON -I$dir -MO=-q,SoN,sereal $pl 2>/dev/null);
    my (undef, undef, $mop, $err) = Chalk::CodeGen::Pipeline->new->run_detail($json, sub { () }, program_mode => 1);
    die "load: $err" if $err;
    return $mop;
}

# pvm 316: `$main::{floor}` after an import of it is main's stash -- its Class.
{
    my $main = mop_of(qq{use UrFloor;\nBEGIN { *floor = \\&UrFloor::floor }\nour \$answer = 42;\nprint floor(2.5), \$answer, "\\n";\n})->for_class('main');
    ok($main && $main->knows_symbols, 'main\'s Class knows its symbols');
    is($main->has_symbol('floor'), 1, 'an import is one');
    is($main->symbol('floor')->{code_from}, 'UrFloor', '... from its module');
    is($main->has_symbol('answer'), 1, 'an our is one');
    is($main->has_symbol('nosuch'), 0, 'what nothing made is not');
    is($main->has_symbol('SIG'), undef, 'what the toolchain made is not answered');
}

# pvm 317: `use UrFloor ()` imports nothing.
is(mop_of(qq{use UrFloor ();\nprint UrFloor::floor(2.5), "\\n";\n})->for_class('main')->has_symbol('floor'), 0, 'use UrFloor () makes no floor');

done_testing;
