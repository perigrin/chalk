# ABOUTME: $/ is a package scalar whose metaobject is chalk's (INPUT_RECORD_SEPARATOR): readline
# ABOUTME: splits on it, undef slurps, `local $/` saves and restores it -- each as perl 5.44.
use 5.42.0;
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
    print $fh $src; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

my $dir = Chalk::Test::Temp->dir;
my $W = q{open my $w, '+>', "D/F$$" or die; print $w "a\nb\nc\n"; close $w;};
for my $src (
    q{print length($/), defined($/) ? " d\n" : " u\n";},
    q{open my $h, '<', \"a\nb\nc\n"; $/ = undef; my $all = <$h>; print length($all), "\n";},
    q{open my $h, '<', \"a--b--c"; $/ = "--"; my @l = <$h>; print scalar(@l), " [$l[0]] [$l[2]]\n";},
    q{use v5.36; sub slurp () { open my $h, '<', \"a\nb\nc\n"; local $/; my $all = <$h>; return $all } my $r = slurp(); my $after = defined $/ ? length $/ : -1; open my $g, '<', \"x\ny\n"; my $l = <$g>; print length($r), " $after [$l]\n";},
    q{use v5.36; sub slurp ($f) { open my $fh, '<', $f or return ''; local $/; return <$fh> // '' } slurp("/nonexistent/x"); my $r = slurp("/nonexistent/y"); open my $g, '<', \"x\ny\n"; my $l = <$g>; print defined $/ ? length $/ : -1, " [$l]\n";},
    qq{use v5.36; $W sub slurp (\$f) { open my \$fh, '<', \$f or return ''; local \$/; return <\$fh> // '' } print length slurp("D/F\$\$"), "\\n";},
    q{use v5.36; sub slurp ($f) { open my $fh, '<', $f or return ''; local $/; return <$fh> // '' } print "[", slurp("/nonexistent/x"), "]\n";},
) {
    ( my $s = $src ) =~ s/\bD\//$dir\//g;
    my $r = tap("$s\n");
    is $r->{verdict}, 'SAME', $src or diag $r->{why} // explain $r;
}

# PARAGRAPH MODE ($/ = "") and RECORD READS ($/ = \N) are refused by name
# where they are read, not answered as a line read.
{
    my $r = tap(qq{open my \$h, '<', \\"a\\n\\nb\\n"; \$/ = ""; my \$p = <\$h>; print length(\$p), "\\n";\n});
    is $r->{verdict}, 'REFUSED', 'paragraph mode is refused';
    like $r->{why} // '', qr/paragraph mode|\$\/ other than/, 'by name' or diag explain $r;
}

# A CHOMP IN A PROGRAM THAT WRITES $/ is refused by name: B::SoN's chomp has
# no memory, so where it is made is not ordered against the store.
{
    my $r = tap(qq{\$/ = "--"; my \$s = "ab--"; chomp \$s; print "[\$s]\\n";\n});
    is $r->{verdict}, 'REFUSED', 'a chomp where $/ is written is refused';
    like $r->{why} // '', qr/a chomp in a program that writes \$\//, 'by name' or diag explain $r;
}

done_testing;
