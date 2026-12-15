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
        if (sentence == null || keyword == null) {
            return false;
        }
        for (String part : keyword.split("\\+")) {
            if (!sentence.contains(part)) {
                return false;
            }
        }
        return true;
    }
}