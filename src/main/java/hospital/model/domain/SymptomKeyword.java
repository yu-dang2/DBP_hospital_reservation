package hospital.model.domain;

import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class SymptomKeyword {

    private Long keywordId;
    private String keyword;
    private double weight;
    private Long deptId;

    public boolean matches(String sentence) {
        return sentence != null
                && keyword != null
                && sentence.contains(keyword);
    }
}