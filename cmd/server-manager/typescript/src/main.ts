import "jquery";
import "bootstrap";
import "bootstrap5-toggle";
import "summernote";
import "multiselect";
import "moment";
import "moment-timezone";
import {EntryPoint} from "./javascript/manager";
import "./Font";

import {RaceControl} from "./RaceControl";
import {CarDetail} from "./CarDetail";
import {TrackDetail} from "./TrackDetail";
import {CarSearch} from "./CarSearch";
import {CarList} from "./CarList";
import {ChangelogPopup} from "./ChangelogPopup";
import {HostedIntroPopup} from "./HostedIntroPopup";
import {Messages} from "./Messages";
import {Results} from "./Results";
import {RaceList} from "./RaceList";
import {SpectatorCar} from "./SpectatorCar";
import {Form} from "./Form";

$(() => {
    new Form();
    EntryPoint();
    new RaceControl();
    new CarDetail();
    new TrackDetail();
    new CarList();
    new ChangelogPopup();
    new HostedIntroPopup();
    Messages.initSummerNote();
    new Results();
    new RaceList();
    new SpectatorCar();

    $(".race-setup").each(function (index, elem) {
        new CarSearch($(elem));
    });
});

declare global {
    interface JQuery {
        multiSelect: any;
        select2: any;
    }
}
