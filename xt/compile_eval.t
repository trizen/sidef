#!perl

use utf8;
use 5.018;
use strict;
use warnings;

use lib qw(lib);
use File::Spec;
use File::Temp qw(tempdir);
use Test::More;

plan tests => 2;

my $dir      = tempdir(CLEANUP => 1);
my $included = File::Spec->catfile($dir, 'included.sf');
my $script   = File::Spec->catfile($dir, 'script.sf');
my $compiled = File::Spec->catfile($dir, 'compiled.pl');

sub write_file {
    my ($file, $content) = @_;
    open my $fh, '>:utf8', $file or die "Can't write `$file`: $!";
    print {$fh} $content;
    close $fh;
}

write_file($included, <<'SIDEF');
func from_file(n) { n * 10 }
SIDEF

write_file($script, <<'SIDEF');
include "included.sf"
var x = 2
define K = 100;K;
say eval("x + K")
eval('x = 50')
say x
say eval('from_file(x)')
say eval('Gauss(1,2) * 3')
say (__FILE__ == __MAIN__)
say DATA.slurp.trim
__DATA__
ș
SIDEF

is(system($^X, '-Ilib', 'bin/sidef', '-c', '-o', $compiled, $script), 0, 'compiled');

# The compiled program does not need the included files
unlink($included);

my $output = `"$^X" "$compiled"`;
utf8::decode($output);

is($output, "102\n50\n500\nGauss(3, 6)\ntrue\nș\n", 'eval in a compiled program');
