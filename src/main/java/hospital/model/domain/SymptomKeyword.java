package hospital.model.domain;

import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class SymptomKeyword {

    private Long keywordId;
    private String keyword;
    private double weight;           // 진료과와의 관련도 (0 초과 1 이하)
    private Long deptId;

    // 증상 문장에 키워드가 포함되어 있는지 확인
    public boolean matches(String sentence) {
        return sentence != null
                && keyword != null
                && sentence.contains(keyword);
    }
}