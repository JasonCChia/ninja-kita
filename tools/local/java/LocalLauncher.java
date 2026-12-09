import java.io.IOException;
import java.io.InputStream;
import java.io.InterruptedIOException;
import java.io.RandomAccessFile;
import java.lang.reflect.InvocationTargetException;
import java.util.Arrays;

/** Supplies reliable console commands to the legacy server under Wine. */
public final class LocalLauncher {
    private static final class ControlStream extends InputStream {
        private final RandomAccessFile file;
        private volatile boolean closed;

        ControlStream(String path) throws IOException {
            file = new RandomAccessFile(path, "r");
        }

        @Override
        public synchronized int read() throws IOException {
            while (!closed) {
                int value = file.read();
                if (value >= 0) return value;
                try {
                    Thread.sleep(100);
                } catch (InterruptedException interrupted) {
                    Thread.currentThread().interrupt();
                    throw new InterruptedIOException("Local console interrupted");
                }
            }
            return -1;
        }

        @Override
        public synchronized int read(byte[] bytes, int offset, int length) throws IOException {
            if (length == 0) return 0;
            int first = read();
            if (first < 0) return -1;
            bytes[offset] = (byte) first;
            int remaining = Math.min(length - 1, available());
            int count = remaining == 0 ? 0 : file.read(bytes, offset + 1, remaining);
            return 1 + Math.max(count, 0);
        }

        @Override
        public synchronized int available() throws IOException {
            return (int) Math.min(Integer.MAX_VALUE, Math.max(0, file.length() - file.getFilePointer()));
        }

        @Override
        public void close() throws IOException {
            closed = true;
            file.close();
        }
    }

    public static void main(String[] arguments) throws Throwable {
        if (arguments.length < 2) throw new IllegalArgumentException("command-file main-class [args]");
        System.setIn(new ControlStream(arguments[0]));
        try {
            Class.forName(arguments[1]).getMethod("main", String[].class)
                .invoke(null, (Object) Arrays.copyOfRange(arguments, 2, arguments.length));
        } catch (InvocationTargetException error) {
            throw error.getCause();
        }
    }
}
