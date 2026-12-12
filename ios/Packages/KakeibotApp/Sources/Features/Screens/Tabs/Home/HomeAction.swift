import Core
import CoreGraphics
import FeatureModels

public enum HomeAction {
    case openSettings
    case openNews
    case openSetup(SetupItem)
    case openEntry(Entry.ID)
    case addEntry(LocalDate)
    case deleteEntry(Entry.ID)
    case showRecords
    case openDay(LocalDate)
    case openRecurrings
    case openRecurring(Recurring.ID)
    case useTemplate(EntryTemplate)
    case addTemplate
    case showAllTemplates
    case openOrderMenu(CGRect)
    case retry
}
