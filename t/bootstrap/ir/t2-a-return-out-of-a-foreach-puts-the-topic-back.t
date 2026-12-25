# ABOUTME: A `return` or a `last` out of a foreach over $_ leaves $_ what it was before the outermost loop left, and
# ABOUTME: the value returned is read before that.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

sub tap ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "use v5.42; use experimental 'class'; no warnings; $src\n"; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

for my $src (
    q{sub g { print $_ // "u" } sub f { for (1..3) { return 5 if g() } } $_ = 7; f(); print "$_\n";
},
    q{sub g { print $_ // "u"; 1 } sub f { my @a = (1,2,3); for (@a) { return 5 if g() } } $_ = 7; f(); print "$_\n";
},
    q{sub g { print $_ // "u"; 1 } sub f { for (1..3) { g(); return 5 if $_ == 2 } return 6 } $_ = 7; f(); print "$_\n";
},
    q{sub g { print $_ // "u"; 1 } sub f { my @a = (1,2,3); for (@a) { g(); return $_ . "r" if $_ == 2 } return 6 } $_ = 7; print f(); print "$_\n";
},
    q{sub g { print $_ // "u"; 1 } sub f { for my $o (1,2) { for (4,5) { g(); return $_ if $o == 2 } } return 6 } $_ = 7; print f(); print "$_\n";
},
    q{sub g { print $_ // "u"; 1 } sub f { my @a = (1,2); for (@a) { for my $x (5,6) { g(); return $x if $x == 6 } } return 6 } $_ = 7; print f(); g(); print "$_\n";
},
    q{sub g { print $_ // "u"; 1 } sub f { my @a = (1,2); for (@a) { my $r = eval { g(); 5 }; return $r if $r } return 6 } $_ = 7; print f(); g(); print "$_\n";
},
) { my $r = tap($src); is $r->{verdict}, 'SAME', $src or diag $r->{why} // explain $r; }

done_testing;
