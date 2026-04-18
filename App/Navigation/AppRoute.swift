import Foundation
import TemplateDomain

enum AppRoute: Hashable {
    case regionGrid
    case regionDetail(BodyRegion)
    case exerciseDetail(ExerciseID)
    case tutorial(ExerciseID)
    case setup(ExerciseID)
    case session(ExerciseID)
    case summary(ExerciseID)
}
