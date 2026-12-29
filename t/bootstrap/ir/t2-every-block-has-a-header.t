# ABOUTME: Every block a T2 program can point at comes from one allocator, which puts a count and a
# ABOUTME: kind in front of it; and a program prints what it printed before.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;
use Chalk::Target::LLVM::Runtime;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

sub file_of ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "use v5.42; $src\n";
    close $fh;
    return $pl;
}

sub same ( $src, $name ) {
    my $r = Chalk::CodeGen::Harness::TapDiff->compare( file_of($src) );
    is $r->{verdict}, 'SAME', $name or diag $r->{why} // '', "\n", $r->{llvm}{out} // '', "want\n", $r->{perl}{out} // '';
}

# t2_cut is the allocator's: it cuts small blocks from a slab. The two sorts
# free their own buffers, which never leave them.
{
    my %asks;
    for my $fn ( split /(?=^define )/m, Chalk::Target::LLVM::Runtime::prelude() ) {
        my ($name) = $fn =~ /\Adefine [^\@]*\@(\w+)/ or next;
        $asks{$name} = 1 if $fn =~ /call [^\@\n]*\@(?:malloc|calloc|realloc)\(/;
    }
    is join( ' ', sort keys %asks ), 't2_alloc t2_asort t2_cut t2_msort t2_realloc', 'only the allocator and the sorts ask for memory';
}

same( 'my $s = "ab"; $s .= "c" for 1 .. 3; print "$s ", "ab", "\n";',     'a constant appended to is not changed' );
same( 'my $s = ""; $s .= "xy" for 1 .. 5000; print length($s), "\n";',      'a string grows from the empty one' );
same( 'my @a; push @a, $_ for 1 .. 40; print "@a\n";',                      'an array grows from nothing' );
same( 'my %h; $h{$_} = $_ for 1 .. 40; print join( ",", map { $h{$_} } 1 .. 40 ), "\n";', 'a hash grows its index' );
same( 'my @a = sort { $b <=> $a } map { $_ * 7 % 101 } 1 .. 100; print "@a\n";', 'a long list is sorted' );
same( 'my $o = qx(echo a; seq 1 3000); print length($o), "\n";',            'a command\'s output outgrows its buffer' );

# CONSTANTS AND STATIC CELLS: a value can point at them too.
{
    my $src = 'our $x = "a\0b"; sub kind ($r) { return ref $r } print length($x), "", "z", kind( \"lit" ), "\n"; $x .= "c"; print length($x), "\n";';
    my $ll  = do { local ( @ARGV, $/ ) = Chalk::CodeGen::Harness::TapDiff->ll_of( file_of($src) ); <> };
    unlike $ll, qr/^\@[\w.]+ = \w+(?: unnamed_addr)? constant \[\d+ x i8\]/m, 'no byte constant is bare';
    unlike $ll, qr/^\@[\w.]+ = \w+ constant %Str/m,                           'no box is bare';
    unlike $ll, qr/^\@[\w.]+ = \w+ global (?:%Scalar|%Meta|\[256 x %Scalar\])/m, 'no static cell or metaobject is bare';
    same( $src, 'a package scalar and a literal, through references' );
}


done_testing;
