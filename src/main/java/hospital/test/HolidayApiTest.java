package hospital.test;

import java.util.List;

import hospital.model.domain.DoctorOff;
import hospital.model.api.HolidayApiClient;

public class HolidayApiTest {

	public static void main(String[] args) throws Exception{
		
		HolidayApiClient client = new HolidayApiClient();
		List<DoctorOff> list = client.fetchHolidays(2026, 10);
		for (DoctorOff off : list) {
		    System.out.println(off.getOffDate() + " " + off.getReason() + " " + off.getSource());
		}
	}

}
