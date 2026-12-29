# ABOUTME: A followed module's own BEGIN block (`our $n; BEGIN { $n = 5 } $n++;`) runs before the statements of
# ABOUTME: its file, and a `my $x;` there keeps what it gave $x. B::SoN left it out: $n was 1 for 6.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;
use Chalk::CodeGen::Harness::LLI;
use Chalk::CodeGen::Harness::TapDiff;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
my $dir = Chalk::Test::Temp->dir;
sub put ( $name, $src ) { open my $o, '>', "$dir/$name" or die $!; print $o $src; close $o; return "$dir/$name" }
put( 'OwnBegin.pm',  'package OwnBegin; our $n; BEGIN { $n = 5 } $n++; sub get { $n } 1;' );
put( 'TwoBegins.pm', 'package TwoBegins; our ( $n, @l ); BEGIN { $n = 5; push @l, "a" } BEGIN { push @l, $n . "b" } push @l, "c"; sub get { "@l" } 1;' );
put( 'Outer.pm',     'package Outer; our $m; BEGIN { $m = 3 } use OwnBegin; $m += OwnBegin::get(); sub get { $m } 1;' );
put( 'MyKeeps.pm',   'package MyKeeps; my $x; BEGIN { $x = 1 } sub get { $x // "u" } 1;' );
put( 'MyStores.pm',  'package MyStores; my $x = 4; my $o; BEGIN { $x = 2; $o = $x + 1 } sub get { $x . ( $o // "u" ) } 1;' );
put( 'MyInBlock.pm', 'package MyInBlock; { my $x; BEGIN { $x = 5 } sub get { $x++ } } 1;' );
put( 'MyInLoop.pm',  'package MyInLoop; our @r; for ( 1, 2 ) { my $x; BEGIN { $x = 5 } push @r, $x // "u"; $x = 1 } 1;' );
for my $src (
    q{package P1; our $n; BEGIN { $n = 5 } $n++; package main; print "$P1::n\n";},
    q{use OwnBegin; print OwnBegin::get(), "$OwnBegin::n\n";},
    q{use TwoBegins; print TwoBegins::get(), "\n";},
    q{use Outer; print Outer::get(), OwnBegin::get(), "\n";},
    q{use Outer; use OwnBegin; use TwoBegins; print Outer::get(), OwnBegin::get(), TwoBegins::get(), "\n";},
    q{use MyKeeps; use MyStores; my $x = 9; print MyKeeps::get(), MyStores::get(), $x, "\n";},
    q{use MyInBlock; print MyInBlock::get(), MyInBlock::get(), "\n";},
) {
    my $r = Chalk::CodeGen::Harness::TapDiff->compare( put( 'p.pl', "use lib '$dir'; $src\n" ), inc => [$dir] );
    is $r->{verdict}, 'SAME', $src or diag "$r->{why}\nT2: $r->{llvm}{out}perl: $r->{perl}{out}";
}
my $r = Chalk::CodeGen::Harness::TapDiff->compare( put( 'p.pl', "use lib '$dir'; use MyInLoop; print qq(\@MyInLoop::r\\n);\n" ), inc => [$dir] );
like "$r->{verdict} $r->{why}", qr/\AREFUSED .*a `my` in a loop, which a BEGIN block shares/s, 'one in a loop is refused by name';
done_testing;
