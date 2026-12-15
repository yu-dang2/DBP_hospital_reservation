
package hospital.model.domain;

import java.util.Date;
import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class Reservation {

    private Long reservationId;
    private Member member;
    private Doctor doctor;
    private Date reservationDate;
    private ReservationStatus status;
    private Date createdAt;
    private Date canceledAt;

    public void cancel() {
        this.status = ReservationStatus.CANCELED;
        this.canceledAt = new Date();
    }

    public void changeSchedule(Date reservationDate) {
        this.reservationDate = reservationDate;
    }

    public boolean isCancelable() {

        if (this.status != ReservationStatus.RESERVED) {
            return false;
        }

        if (this.reservationDate == null) {
            return false;
        }

        long remainingTime =
            this.reservationDate.getTime() - System.currentTimeMillis();

        long requiredTime = 24L * 60 * 60 * 1000;

        return remainingTime >= requiredTime;
    }
}