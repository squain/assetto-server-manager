export class SpectatorCar {
    private $spectatorToggle: JQuery;

    public constructor() {
        this.$spectatorToggle = $(".spectator-toggle");

        if (!this.$spectatorToggle.length) {
            return;
        }

        // Use standard change event which our bootstrapSwitch compatibility layer will handle
        this.$spectatorToggle.on('change', () => { this.toggleSpectatorOptions() });
        this.toggleSpectatorOptions();
    }

    public toggleSpectatorOptions() {
        // The is(':checked') can be used directly, but we maintain compatibility with bootstrapSwitch('state')
        if (this.$spectatorToggle.bootstrapSwitch('state')) {
            $(".visible-spectator-enabled").show();
        } else {
            $(".visible-spectator-enabled").hide();
        }
    }
}
