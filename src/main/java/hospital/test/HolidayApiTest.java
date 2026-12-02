package hospital.test;

import java.io.InputStream;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.util.Properties;

public class HolidayApiTest {

	public static void main(String[] args) throws Exception{
		Properties prop = new Properties();
		InputStream input = HolidayApiTest.class.getResourceAsStream("/api.properties");
		prop.load(input);
		String key = prop.getProperty("holiday.serviceKey");
		String url = "http://apis.data.go.kr/B090041/openapi/service/SpcdeInfoService/getRestDeInfo" + "?serviceKey=" +"1d68e29c8a0f98d4cd97b7d0f138b7380fcba1ecf190402ce68cc496c7e49d79" + "&solYear=" + "2026" + "&solMonth=" + "12&" + "&numOfRows=50";

		HttpClient client  = HttpClient.newHttpClient();
		HttpRequest request = HttpRequest.newBuilder(URI.create(url)).GET().build();
		HttpResponse<String> response =client.send(request, HttpResponse.BodyHandlers.ofString());
		
		System.out.println("상태 코드 : " +  response.statusCode() );
		System.out.println(response.body());
	}

}
