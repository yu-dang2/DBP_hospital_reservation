package hospital.test;

import java.io.StringReader;
import java.util.List;

import javax.xml.parsers.DocumentBuilderFactory;

import org.xml.sax.InputSource;

import hospital.model.api.HolidayApiClient;
import hospital.model.domain.DoctorOff;

public class HolidayApiTest {

	public static void main(String[] args) throws Exception{
		
		HolidayApiClient client = new HolidayApiClient();
		List<DoctorOff> list = client.fetchHolidays(2026, 10);
		for (DoctorOff off : list) {
		    System.out.println(off.getOffDate() + " " + off.getReason() + " " + off.getSource());
		}
	
		String evil = "<?xml version=\"1.0\"?>"
		        + "<!DOCTYPE r [<!ENTITY e SYSTEM \"file:///etc/passwd\">]>"
		        + "<r>&e;</r>";
	
		DocumentBuilderFactory factory = DocumentBuilderFactory.newInstance();
		factory.setFeature("http://apache.org/xml/features/disallow-doctype-decl", true);
		try {
		    factory.newDocumentBuilder().parse(new InputSource(new StringReader(evil)));
		    System.out.println("실패: DOCTYPE이 거부되지 않았어요");
		} catch (Exception e) {
		    System.out.println("성공: 거부됨 - " + e.getMessage());
		}
	}
}
