@Grapes([
    @Grab(group = 'org.apache.commons', module = 'commons-csv', version = '1.9.0'),
    @Grab('commons-io:commons-io:2.11.0')
])
@Grab('org.yaml:snakeyaml:2.0')
import org.apache.commons.csv.CSVFormat

println CSVFormat.DEFAULT
