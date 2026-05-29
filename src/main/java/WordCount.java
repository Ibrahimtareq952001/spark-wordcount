import org.apache.spark.SparkConf;
import org.apache.spark.api.java.JavaPairRDD;
import org.apache.spark.api.java.JavaRDD;
import org.apache.spark.api.java.JavaSparkContext;
import scala.Tuple2;

import java.util.Arrays;

public class WordCount {

    public static void main(String[] args) {
        if (args.length < 2) {
            System.err.println("Usage: WordCount <input_path> <output_path>");
            System.err.println("  HDFS : java -jar wordcount-1.0.jar hdfs://localhost:9000/input/file.txt hdfs://localhost:9000/output/wc");
            System.err.println("  Local: java -jar wordcount-1.0.jar input.txt output/");
            System.exit(1);
        }

        String inputPath  = args[0];
        String outputPath = args[1];

        SparkConf conf = new SparkConf().setAppName("WordCount - CS432");
        // Fall back to local mode when no cluster master is configured
        if (!conf.contains("spark.master")) {
            conf.setMaster("local[*]");
        }

        JavaSparkContext sc = new JavaSparkContext(conf);
        sc.setLogLevel("WARN");

        // Step 1 — read each line of the input file into an RDD
        JavaRDD<String> lines = sc.textFile(inputPath);

        // Step 2 — split lines into words, normalize, count
        // cache() keeps the RDD in memory so saveAsTextFile and count() share one computation pass
        JavaPairRDD<String, Integer> wordCounts = lines
                .flatMap(line -> Arrays.asList(line.split("[^a-zA-Z]+")).iterator())
                .filter(word -> !word.isEmpty())
                .mapToPair(word -> new Tuple2<>(word.toLowerCase(), 1))
                .reduceByKey(Integer::sum)
                .sortByKey()
                .cache();

        // Step 3 — write results to output path (HDFS or local)
        wordCounts.saveAsTextFile(outputPath);

        System.out.println("Done. Distinct words: " + wordCounts.count());
        System.out.println("Results written to: " + outputPath);

        sc.stop();
    }
}
