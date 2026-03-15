import networkx as nx
import matplotlib.pyplot as plt

class Idea:
    def __init__(self, content):
        self.content = content
        self.connections = {
            "cause_and_effect": [],
            "comparison": [],
            "contrast": [],
            "sequence": [],
            "example": [],
            "definition": [],
            "elaboration": [],
            "generalization": [],
            "analogy": [],
            "summarization": [],
            "categorization": [],
            "argumentation": [],
            "question_and_answer": [],
            "narration": [],
            "juxtaposition": [],
            "association": [],
            "chronology": [],
            "process": [],
            "correlation": [],
            "hierarchy": []
        }

    def connect(self, other_idea, connection_type):
        if connection_type in self.connections:
            self.connections[connection_type].append(other_idea)
        else:
            raise ValueError(f"Unknown connection type: {connection_type}")

    def get_connections(self, connection_type=None):
        if connection_type:
            return self.connections.get(connection_type, [])
        else:
            return self.connections

    def __repr__(self):
        return f"Idea(content={self.content})"

def visualize_ideas(ideas):
    G = nx.DiGraph()

    for idea in ideas:
        G.add_node(idea.content)
        for connection_type, connected_ideas in idea.connections.items():
            for connected_idea in connected_ideas:
                G.add_edge(idea.content, connected_idea.content, connection=connection_type)

    pos = nx.spring_layout(G)
    edge_labels = {(u, v): d['connection'] for u, v, d in G.edges(data=True)}

    plt.figure(figsize=(12, 8))
    nx.draw(G, pos, with_labels=True, node_color='lightblue', node_size=3000, font_size=10, font_weight='bold', arrows=True)
    nx.draw_networkx_edge_labels(G, pos, edge_labels=edge_labels, font_color='red')

    plt.title("Idea Connections Visualization")
    plt.show()

# Example usage:
idea1 = Idea("User clicks a button")
idea2 = Idea("System logs the action")
idea3 = Idea("The button color changes")
idea4 = Idea("System sends a notification")

# Connecting ideas
idea1.connect(idea2, "cause_and_effect")
idea1.connect(idea3, "cause_and_effect")
idea1.connect(idea4, "cause_and_effect")
idea2.connect(idea4, "sequence")
idea3.connect(idea4, "juxtaposition")

# Recursive connection
idea1.connect(idea1, "elaboration")

# Visualize ideas
ideas = [idea1, idea2, idea3, idea4]
visualize_ideas(ideas)
