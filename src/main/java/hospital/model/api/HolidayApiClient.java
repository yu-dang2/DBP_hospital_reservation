package hospital.model.api;

import java.io.InputStream;
import java.io.StringReader;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.text.SimpleDateFormat;
import java.time.Duration;
import java.util.ArrayList;
import java.util.List;
import java.util.Properties;

import javax.xml.parsers.DocumentBuilderFactory;

import org.w3c.dom.Document;
import org.w3c.dom.Element;
import org.w3c.dom.NodeList;
import org.xml.sax.InputSource;

import hospital.model.domain.DoctorOff;
import hospital.model.domain.OffSource;

public class HolidayApiClient {
	private static final String URL = "https://apis.data.go.kr/B090041/openapi/service/SpcdeInfoService/getRestDeInfo";

	public List<DoctorOff> fetchHolidays(int year, int month) throws Exception {
		String xml = requestXml(year, month);

		DocumentBuilderFactory factory = DocumentBuilderFactory.newInstance();
		factory.setFeature("http://apache.org/xml/features/disallow-doctype-decl", true);
		factory.setFeature("http://xml.org/sax/features/external-general-entities", false);
		factory.setFeature("http://xml.org/sax/features/external-parameter-entities", false);
		factory.setXIncludeAware(false);		
		Document doc = factory.newDocumentBuilder().parse(new InputSource(new StringReader(xml)));

		String resultCode = getText(doc.getDocumentElement(), "resultCode");
		if (!"00".equals(resultCode)) {
			throw new Exception("공휴일 API 오류: " + resultCode);
		}

		List<DoctorOff> holidays = new ArrayList<>();
		SimpleDateFormat format = new SimpleDateFormat("yyyyMMdd");
		NodeList items = doc.getElementsByTagName("item");

		for (int i = 0; i < items.getLength(); i++) {
			Element item = (Element) items.item(i);

			String isHoliday = getText(item, "isHoliday");
			if (!"Y".equals(isHoliday)) {
				continue;
			}

			DoctorOff off = new DoctorOff();
			off.setOffDate(format.parse(getText(item, "locdate")));
			off.setReason(getText(item, "dateName"));
			off.setSource(OffSource.HOLIDAY_API);
			holidays.add(off);
		}
		return holidays;
	}

	private String getText(Element parent, String tagName) {
		return parent.getElementsByTagName(tagName).item(0).getTextContent();
	}

	private String requestXml(int year, int month) throws Exception {
		Properties prop = new Properties();
		InputStream input = HolidayApiClient.class.getResourceAsStream("/api.properties");
		prop.load(input);
		input.close();
		String key = prop.getProperty("holiday.serviceKey");
		String url = URL + "?serviceKey=" + key + "&solYear=" + year + "&solMonth=" + String.format("%02d", month)
				+ "&numOfRows=50";

		HttpClient client = HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(5)).build();
		HttpRequest request = HttpRequest.newBuilder(URI.create(url)).timeout(Duration.ofSeconds(5)).GET().build();
		HttpResponse<String> response = client.send(request, HttpResponse.BodyHandlers.ofString());
		
		//System.out.println("상태 코드 : " + response.statusCode());
		return (response.body());
	}

}
