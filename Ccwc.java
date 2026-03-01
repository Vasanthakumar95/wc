import java.io.*;
import java.nio.charset.*;
import java.nio.file.*;
import java.util.*;

public class Ccwc {

    public static void main(String[] args) {
        List<String> flags = new ArrayList<>();
        String filename = null;

        for (String arg : args) {
            if (arg.startsWith("-") && arg.length() > 1) {
                for (int i = 1; i < arg.length(); i++) {
                    char c = arg.charAt(i);
                    switch (c) {
                        case 'c': case 'l': case 'w': case 'm':
                            flags.add(String.valueOf(c));
                            break;
                        default:
                            System.err.println("ccwc: illegal option -- " + c);
                            System.exit(1);
                    }
                }
            } else {
                filename = arg;
            }
        }

        if (flags.isEmpty()) {
            flags.add("l");
            flags.add("w");
            flags.add("c");
        }

        byte[] bytes;
        try {
            if (filename != null) {
                Path path = Paths.get(filename);
                if (!Files.exists(path)) {
                    System.err.println("ccwc: " + filename + ": open: No such file or directory");
                    System.exit(1);
                }
                bytes = Files.readAllBytes(path);
            } else {
                bytes = System.in.readAllBytes();
            }
        } catch (IOException e) {
            System.err.println("ccwc: " + e.getMessage());
            System.exit(1);
            return;
        }

        long[] counts = new long[flags.size()];
        for (int i = 0; i < flags.size(); i++) {
            counts[i] = compute(bytes, flags.get(i));
        }

        // Field width: minimum 7 (matches BSD wc), grows if counts are larger
        int width = 7;
        for (long count : counts) {
            int digits = String.valueOf(count).length();
            if (digits > width) width = digits;
        }

        StringBuilder sb = new StringBuilder();
        for (long count : counts) {
            sb.append(String.format("%" + width + "d", count));
        }

        if (filename != null) {
            sb.append(" ").append(filename);
        }

        System.out.println(sb);
    }

    private static long compute(byte[] bytes, String flag) {
        switch (flag) {
            case "c":
                return bytes.length;
            case "l": {
                long count = 0;
                for (byte b : bytes) {
                    if (b == '\n') count++;
                }
                return count;
            }
            case "w": {
                String text = new String(bytes, Charset.defaultCharset());
                String trimmed = text.trim();
                if (trimmed.isEmpty()) return 0;
                return trimmed.split("\\s+").length;
            }
            case "m": {
                return new String(bytes, Charset.defaultCharset()).length();
            }
            default:
                return 0;
        }
    }
}
