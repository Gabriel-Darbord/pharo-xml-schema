import java.io.File;
import java.io.FileInputStream;
import java.io.PrintWriter;
import java.util.Arrays;
import javax.xml.transform.stream.StreamSource;
import javax.xml.validation.Schema;
import javax.xml.validation.Validator;
import org.apache.xerces.dom.DOMInputImpl;
import org.xml.sax.ErrorHandler;
import org.xml.sax.SAXException;
import org.xml.sax.SAXParseException;

/**
 * Validate every document of some directories with Xerces-J, and write one line for each:
 * valid or invalid, the name of the document, and the first error.
 *
 * java -cp jars/xercesImpl.jar:jars/xml-apis.jar comparison/Answers.java SCHEMA OUTPUT DIRECTORY...
 */
public class Answers {
	static String first;

	public static void main(String[] args) throws Exception {
		File schemaFile = new File(args[0]);
		File directory = schemaFile.getAbsoluteFile().getParentFile();
		var factory = new org.apache.xerces.jaxp.validation.XMLSchemaFactory();
		factory.setResourceResolver((type, namespace, publicId, systemId, base) -> {
			if (systemId == null || !systemId.startsWith("http"))
				return null;
			// CycloneDX names the schema of SPDX by its address. Nothing comes from the network.
			File file = new File(directory, systemId.substring(systemId.lastIndexOf('/') + 1) + ".xsd");
			var input = new DOMInputImpl(publicId, file.toURI().toString(), base);
			return input;
		});
		Schema schema = factory.newSchema(schemaFile);
		try (var out = new PrintWriter(args[1], "UTF-8")) {
			for (int i = 2; i < args.length; i++) {
				File[] files = new File(args[i]).listFiles((d, name) -> name.endsWith(".xml"));
				Arrays.sort(files);
				for (File file : files) {
					String error = validate(schema.newValidator(), file);
					out.println((error == null ? "valid" : "invalid") + "\t" + args[i] + "/" + file.getName()
							+ (error == null ? "" : "\t" + error.replaceAll("\\s+", " ")));
				}
			}
		}
	}

	static String validate(Validator validator, File file) throws Exception {
		first = null;
		validator.setErrorHandler(new ErrorHandler() {
			public void warning(SAXParseException e) { }
			public void error(SAXParseException e) { if (first == null) first = e.getLineNumber() + ": " + e.getMessage(); }
			public void fatalError(SAXParseException e) throws SAXException { error(e); throw e; }
		});
		try (var stream = new FileInputStream(file)) {
			validator.validate(new StreamSource(stream, file.toURI().toString()));
		} catch (SAXException e) {
			if (first == null) first = e.getMessage();
		}
		return first;
	}
}
