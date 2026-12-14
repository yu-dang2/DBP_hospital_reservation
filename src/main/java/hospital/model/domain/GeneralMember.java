package hospital.model.domain;

// member가 추상 클래스이므로 일반 회원은 이 클래스를 상속받아 구현

public class GeneralMember extends Member {

    public GeneralMember() {
        super();
    }

    @Override
    public boolean isAdmin() {
        return false;
    }
}
