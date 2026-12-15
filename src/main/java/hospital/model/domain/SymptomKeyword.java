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
            if (!containsAny(sentence, part.split("\\|"))) {
                return false;
            }
        }
        return true;
    }

    private boolean containsAny(String sentence, String[] words) {
        for (String word : words) {
            if (sentence.contains(word)) {
                return true;
            }
        }
        return false;
    }
}