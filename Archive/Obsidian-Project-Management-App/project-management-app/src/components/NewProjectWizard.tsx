import { useState } from "react";
import formData from "../formData.json";
import { useProjectsContext } from "../context/ProjectsContext";
import { useUiLayoutContext } from "../context/UiContext";

const NewProjectWizard = () => {
  const data: FormQuestions = formData;
  const [answers, setAnswers] = useState<ExtraProjectInfo>({});
  const [projectTitle, setProjectTitle] = useState<string>("");
  const [showMoreSettings, setShowMoreSettings] = useState<boolean>(false);
  const { handleAddProject } = useProjectsContext();
  const { setNewProjectFormCancelled, setNewProjectFormSubmitted } = useUiLayoutContext();

  const handleCancelNewProject = () => {
    setNewProjectFormCancelled(true);
  };

  const handleCreateNewProject = () => {
    handleAddProject(projectTitle, answers);
    setNewProjectFormSubmitted(true);
  };

  const handleAnswer = (questionValue: string, answerValue: string) => {
    setAnswers((prevAnswers) => {
      const newAnswers = {
        ...prevAnswers,
        [questionValue]: answerValue,
      };
      return newAnswers;
    });
  };

  return (
    <div className="flex flex-col items-center justify-center p-4">
      <div className="bg-white dark:bg-zinc-900 p-8 rounded-lg shadow-md w-full max-w-lg">
        <label className="block text-lg font-medium text-gray-700 dark:text-gray-200 mb-4">
          Project Title:
          <input
            type="text"
            value={projectTitle}
            onChange={(e) => setProjectTitle(e.target.value)}
            className="mt-1 block w-full px-3 py-2 border border-gray-300 dark:border-gray-700 rounded-md shadow-sm focus:outline-none focus:ring-gray-400 focus:border-gray-400 dark:bg-gray-800 dark:text-gray-200"
          />
        </label>

        <button
          onClick={() => setShowMoreSettings(!showMoreSettings)}
          className="bg-gray-600 text-white px-3 py-1 rounded-md shadow-sm mb-4 hover:bg-gray-700 transition duration-200 dark:bg-gray-500 dark:hover:bg-gray-600"
        >
          {showMoreSettings ? "Hide Settings" : "More Settings"}
        </button>

        {showMoreSettings && (
          <Question
            question={data.questions[0]}
            onAnswer={handleAnswer}
          />
        )}

        <div className="flex justify-between mt-6">
          <button
            onClick={handleCreateNewProject}
            className="bg-gray-600 text-white px-3 py-1 rounded-md shadow-sm hover:bg-gray-700 transition duration-200 dark:bg-gray-500 dark:hover:bg-gray-600"
          >
            Create Project
          </button>
          <button
            onClick={handleCancelNewProject}
            className="bg-gray-600 text-white px-3 py-1 rounded-md shadow-sm hover:bg-gray-700 transition duration-200 dark:bg-gray-500 dark:hover:bg-gray-600"
          >
            Cancel
          </button>
        </div>
      </div>
    </div>
  );
};

export default NewProjectWizard;

type QuestionProps = {
  question: FormQuestion;
  onAnswer: (questionValue: string, answerValue: string) => void;
};

const Question: React.FC<QuestionProps> = ({ question, onAnswer }) => {
  const [selectedAnswer, setSelectedAnswer] = useState<FormAnswer | null>(null);

  const handleAnswerSelect = (answer: FormAnswer) => {
    setSelectedAnswer(answer);
    onAnswer(question.value, answer.value);
  };

  return (
    <div className="mt-4">
      <h3 className="text-md font-medium text-gray-700 dark:text-gray-200 mb-2">{question.label}</h3>
      {question.answers &&
        question.answers.map((answer) => (
          <div key={answer.value} className="mb-2">
            <label className="inline-flex items-center">
              <input
                type="radio"
                name={question.value}
                value={answer.value}
                onChange={() => handleAnswerSelect(answer)}
                className="form-radio text-gray-600 transition duration-200 dark:bg-gray-800 dark:text-gray-200"
              />
              <span className="ml-2 text-gray-700 dark:text-gray-200">{answer.label}</span>
            </label>
          </div>
        ))}
      {selectedAnswer &&
        selectedAnswer.questions &&
        selectedAnswer.questions.map((subQuestion) => (
          <Question
            key={subQuestion.value}
            question={subQuestion}
            onAnswer={onAnswer}
          />
        ))}
    </div>
  );
};
