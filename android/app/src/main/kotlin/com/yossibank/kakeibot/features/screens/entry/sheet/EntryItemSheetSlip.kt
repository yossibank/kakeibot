package com.yossibank.kakeibot.features.screens.entry.sheet

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.unit.dp
import com.yossibank.kakeibot.designsystem.components.input.CompactKeypad
import com.yossibank.kakeibot.designsystem.components.input.CompactKeypadAccessory
import com.yossibank.kakeibot.designsystem.theme.LocalThemeStyle
import com.yossibank.kakeibot.designsystem.theme.Palette
import com.yossibank.kakeibot.designsystem.theme.Radius
import com.yossibank.kakeibot.designsystem.theme.Spacing
import com.yossibank.kakeibot.designsystem.theme.radius
import com.yossibank.kakeibot.featuremodels.screens.entry.model.EntryModel
import com.yossibank.kakeibot.featuremodels.screens.entry.sheet.EntryItemModel

@Composable
fun EntryItemSlip(
    model: EntryModel,
    items: EntryItemModel,
) {
    val corner = LocalThemeStyle.current.corner.radius(Radius.xxl)

    val shape = RoundedCornerShape(
        topStart = corner,
        topEnd = corner,
    )

    Column(
        modifier = Modifier
            .fillMaxWidth()
            .shadow(
                elevation = 14.dp,
                shape = shape,
                ambientColor = Palette.shadow,
                spotColor = Palette.shadow,
            ).clip(shape)
            .background(Palette.paper)
            .padding(bottom = Spacing.s),
    ) {
        EntryItemDock(
            model = model,
            items = items,
        )

        if (!items.output.isNaming) {
            Column(
                modifier = Modifier.padding(horizontal = Spacing.l),
                verticalArrangement = Arrangement.spacedBy(Spacing.s),
            ) {
                EntryItemPriceRow(
                    model = model,
                    items = items,
                )

                CompactKeypad(
                    accessories = listOf(
                        CompactKeypadAccessory(
                            title = "値引",
                            isActive = items.state.fields.draft.isDiscount,
                            onPress = items.state::toggleDiscount,
                        ),
                    ),
                    onKey = items.state::press,
                )
            }
        }
    }
}
