import { useState } from "react";
import { useUiLayoutContext } from "../context/UiContext";



const BottomDrawer = () => {
    const {
        bottomDrawerUi,
    } = useUiLayoutContext();

    const tabs = bottomDrawerUi.tabs;
    const [activeTab, setActiveTab] = useState(0);

    return (
        <div className="flex flex-col w-full">
            <div className="flex flex-row w-full bg-zinc-700 px-2 pt-1">
                {bottomDrawerUi.tabs.map((tab, index) => (
                    <button
                        key={index}
                        className={`py-1 px-4 rounded-t-md ${
                            activeTab === index ? "bg-zinc-900 text-slate-200" : ""
                        }`}
                        onClick={() => setActiveTab(index)}
                    >
                        {tab.icon}
                        {tab.header}
                    </button>
                ))}
            </div>
            <div className="flex flex-col w-full h-full p-2">
                {tabs[activeTab].component}
            </div>
        </div>
    );
};

export default BottomDrawer;
